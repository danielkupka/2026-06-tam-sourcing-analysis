library(tidyverse)
library(here)
library(fs)
library(glue)
library(maps)

source(here("theme", "clay_ggplot.R"))
source(here("scripts", "_dataset.R"))

dir_create(here("data", "processed"))
dir_create(here("output", "charts"))

data_file <- resolve_data_file()
df <- read_project_csv(data_file)

location_col <- case_when(
  "in_location" %in% names(df) ~ "in_location",
  "hq_address" %in% names(df) ~ "hq_address",
  "location" %in% names(df) ~ "location",
  "address" %in% names(df) ~ "address",
  TRUE ~ NA_character_
)

if (is.na(location_col)) {
  stop("No location-like column found. Expected one of: in_location, hq_address, location, address.")
}

location_candidates <- df |>
  mutate(row_id = row_number()) |>
  filter(!is.na(.data[[location_col]]), .data[[location_col]] != "") |>
  mutate(
    map_location = .data[[location_col]],
    map_city = str_squish(str_remove(map_location, ",.*$"))
  )

label_cols <- intersect(
  c("normalized_company_name", "legal_company_name", "in_company_name", "company_name", "name"),
  names(location_candidates)
)

if (length(label_cols) > 0) {
  location_candidates <- location_candidates |>
    mutate(map_label = coalesce(!!!syms(label_cols)))
} else {
  location_candidates <- location_candidates |>
    mutate(map_label = glue("Row {row_id}"))
}

if (!"list" %in% names(location_candidates)) {
  location_candidates <- location_candidates |>
    mutate(list = "Sample")
}

if ("country" %in% names(location_candidates)) {
  location_candidates <- location_candidates |>
    mutate(map_country = country)
} else {
  location_candidates <- location_candidates |>
    mutate(map_country = NA_character_)
}

location_candidates <- location_candidates |>
  mutate(
    map_country = case_when(
      !is.na(map_country) & map_country != "" ~ map_country,
      str_detect(map_location, regex("germany|deutschland", ignore_case = TRUE)) ~ "Germany",
      TRUE ~ NA_character_
    ),
    map_country = recode(map_country, Deutschland = "Germany")
  )

city_lookup <- maps::world.cities |>
  as_tibble() |>
  transmute(
    map_city = name,
    map_country = country.etc,
    longitude = long,
    latitude = lat
  ) |>
  mutate(
    city_key = str_to_lower(map_city),
    country_key = str_to_lower(map_country)
  ) |>
  distinct(city_key, country_key, .keep_all = TRUE)

all_mapped_accounts <- location_candidates |>
  mutate(
    city_key = str_to_lower(map_city),
    country_key = str_to_lower(map_country)
  ) |>
  left_join(city_lookup, by = c("city_key", "country_key"), suffix = c("", "_lookup")) |>
  mutate(
    map_city = coalesce(map_city_lookup, map_city),
    map_country = coalesce(map_country_lookup, map_country),
    contact_count = if ("total_unique_contacts_found_germany" %in% names(df)) {
      total_unique_contacts_found_germany
    } else {
      NA_real_
    }
  ) |>
  select(
    row_id,
    map_label,
    map_location,
    map_city,
    map_country,
    longitude,
    latitude,
    segment = list,
    contact_count
  )

mapped_accounts <- all_mapped_accounts |>
  filter(!is.na(longitude), !is.na(latitude)) |>
  group_by(segment) |>
  slice_head(n = 10) |>
  ungroup() |>
  slice_head(n = 20)

unmapped_accounts <- all_mapped_accounts |>
  filter(is.na(longitude) | is.na(latitude))

readr::write_csv(mapped_accounts, here("data", "processed", "sample_location_map_points.csv"))
readr::write_csv(unmapped_accounts, here("data", "processed", "sample_location_map_unmapped.csv"))

plot_points <- mapped_accounts |>
  filter(!is.na(longitude), !is.na(latitude))

if (nrow(plot_points) == 0) {
  stop("No sampled locations could be matched to city-level coordinates.")
}

unmapped_count <- nrow(unmapped_accounts)

world_map <- map_data("world") |>
  filter(region %in% c("Germany", "Austria", "Switzerland", "France", "Netherlands", "Belgium", "Poland", "Czech Republic", "Denmark"))

map_bounds <- list(
  x = range(plot_points$longitude, na.rm = TRUE) + c(-1.5, 1.5),
  y = range(plot_points$latitude, na.rm = TRUE) + c(-1.0, 1.0)
)

sample_map <- ggplot() +
  geom_polygon(
    data = world_map,
    aes(x = long, y = lat, group = group),
    fill = clay_colors[["surface"]],
    color = clay_colors[["grid"]],
    linewidth = 0.25
  ) +
  geom_point(
    data = plot_points,
    aes(
      x = longitude,
      y = latitude,
      color = segment,
      size = pmax(contact_count, 1, na.rm = TRUE)
    ),
    alpha = 0.88
  ) +
  ggrepel::geom_text_repel(
    data = plot_points |>
      group_by(map_city) |>
      slice_head(n = 1) |>
      ungroup(),
    aes(x = longitude, y = latitude, label = map_city),
    size = 4.5,
    color = clay_colors[["ink"]],
    min.segment.length = 0,
    segment.color = clay_colors[["grid"]],
    box.padding = 0.45,
    max.overlaps = 12
  ) +
  coord_quickmap(
    xlim = map_bounds$x,
    ylim = map_bounds$y,
    expand = FALSE
  ) +
  scale_color_clay() +
  scale_size_continuous(range = c(4.5, 11), guide = "none") +
  labs(
    title = "Sample Locations",
    subtitle = glue("{nrow(plot_points)} account rows matched by city"),
    caption = "Exploratory sample. Points are account rows, not people."
  ) +
  theme_clay(grid = "none") +
  theme(
    plot.title = element_text(hjust = 0, size = 33, margin = margin(b = 8)),
    plot.subtitle = element_text(hjust = 0, size = 20, lineheight = 1.15, margin = margin(b = 20)),
    plot.caption = element_text(hjust = 0, size = 13, margin = margin(t = 18)),
    axis.text.x = element_blank(),
    axis.text.y = element_blank(),
    axis.title = element_blank(),
    axis.ticks = element_blank(),
    legend.position = "bottom",
    panel.grid = element_blank()
  )

save_linkedin(
  sample_map,
  here("output", "charts", "sample_location_map_square.png"),
  size = "square"
)

save_linkedin(
  sample_map,
  here("output", "charts", "sample_location_map_portrait.png"),
  size = "portrait"
)

cli::cli_alert_success("Sample location map written to output/charts/")
cli::cli_alert_info("Mapped {nrow(plot_points)} sampled rows. Unmapped candidates written to data/processed/.")
