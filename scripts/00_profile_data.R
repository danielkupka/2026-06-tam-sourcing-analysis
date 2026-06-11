library(tidyverse)
library(janitor)
library(skimr)
library(here)
library(fs)
library(glue)

source(here("scripts", "_dataset.R"))

dir_create(here("output", "profiles"))

data_file <- resolve_data_file()
raw_data <- read_project_csv(data_file)

profile_summary <- skimr::skim(raw_data)

column_types <- tibble(
  column = names(raw_data),
  type = map_chr(raw_data, ~ paste(class(.x), collapse = ", ")),
  missing = map_int(raw_data, ~ sum(is.na(.x))),
  missing_pct = map_dbl(raw_data, ~ mean(is.na(.x))),
  unique_values = map_int(raw_data, n_distinct)
)

missingness <- raw_data |>
  summarise(across(everything(), ~ mean(is.na(.x)))) |>
  pivot_longer(everything(), names_to = "column", values_to = "missing_pct") |>
  arrange(desc(missing_pct))

duplicate_rows <- raw_data |>
  duplicated() |>
  sum()

readr::write_csv(column_types, here("output", "profiles", "column_types.csv"))
readr::write_csv(missingness, here("output", "profiles", "missingness.csv"))
readr::write_csv(as_tibble(profile_summary), here("output", "profiles", "skim_summary.csv"))

summary_text <- c(
  glue("Data file: {data_file}"),
  glue("Rows: {nrow(raw_data)}"),
  glue("Columns: {ncol(raw_data)}"),
  glue("Duplicate rows: {duplicate_rows}"),
  "",
  "Highest missingness:",
  missingness |>
    slice_head(n = 10) |>
    mutate(line = glue("- {column}: {scales::percent(missing_pct, accuracy = 0.1)}")) |>
    pull(line)
)

writeLines(summary_text, here("output", "profiles", "profile_summary.txt"))

cli::cli_alert_success("Profile written to output/profiles/")
