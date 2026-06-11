library(tidyverse)
library(here)
library(fs)
library(glue)
library(ggrepel)

source(here("theme", "clay_ggplot.R"))
source(here("scripts", "_dataset.R"))

dir_create(here("output", "charts"))

data_file <- resolve_data_file()
df <- read_project_csv(data_file)
chart_note <- glue("Source: {short_file_label(data_file)}")

categorical_cols <- df |>
  select(where(~ is.character(.x) || is.factor(.x) || is.logical(.x))) |>
  select(where(~ dplyr::n_distinct(.x, na.rm = TRUE) >= 2 && dplyr::n_distinct(.x, na.rm = TRUE) <= 30)) |>
  names()

numeric_cols <- df |>
  select(where(is.numeric)) |>
  names()

if (length(categorical_cols) > 0) {
  chart_col <- categorical_cols[[1]]

  chart_data <- df |>
    transmute(value = as.character(.data[[chart_col]])) |>
    filter(!is.na(value), value != "") |>
    count(value, sort = TRUE) |>
    slice_head(n = 10) |>
    mutate(value = fct_reorder(value, n))

  draft_chart <- chart_data |>
    ggplot(aes(x = n, y = value, fill = value)) +
    geom_col(width = 0.72, show.legend = FALSE) +
    geom_text(
      aes(label = label_key_number(n)),
      hjust = -0.18,
      size = 5.2,
      color = clay_colors[["ink"]]
    ) +
    scale_x_continuous(
      labels = label_key_number,
      expand = expansion(mult = c(0, 0.18))
    ) +
    scale_fill_clay() +
    labs(
      title = glue("Top {pretty_column_name(chart_col)} segments"),
      subtitle = "First draft chart: a simple ranking to start the story-finding pass.",
      caption = chart_note
    ) +
    theme_clay(grid = "x") +
    theme(
      axis.text.y = element_text(face = "bold", color = clay_colors[["ink"]]),
      axis.text.x = element_blank()
    )
} else if (length(numeric_cols) > 0) {
  chart_col <- numeric_cols[[1]]

  draft_chart <- df |>
    filter(!is.na(.data[[chart_col]])) |>
    ggplot(aes(x = .data[[chart_col]])) +
    geom_histogram(
      bins = 28,
      fill = clay_colors[["orange"]],
      color = clay_colors[["paper"]],
      linewidth = 0.35
    ) +
    scale_x_continuous(labels = label_key_number) +
    scale_y_continuous(labels = label_key_number) +
    labs(
      title = glue("Distribution of {pretty_column_name(chart_col)}"),
      subtitle = "First draft chart: check the shape before turning this into a claim.",
      caption = chart_note
    ) +
    theme_clay(grid = "y")
} else {
  stop("No usable categorical or numeric columns found for a first draft chart.")
}

save_linkedin(
  draft_chart,
  here("output", "charts", "draft_square.png"),
  size = "square"
)

save_linkedin(
  draft_chart +
    labs(
      subtitle = "Portrait format gives the headline, annotation, and caption more room for LinkedIn."
    ),
  here("output", "charts", "draft_portrait.png"),
  size = "portrait"
)

cli::cli_alert_success("Draft charts written to output/charts/")
