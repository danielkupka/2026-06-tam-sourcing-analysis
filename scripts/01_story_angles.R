library(tidyverse)
library(here)
library(fs)
library(glue)

source(here("scripts", "_dataset.R"))

dir_create(here("reports"))

data_file <- resolve_data_file()
df <- read_project_csv(data_file)

numeric_cols <- df |>
  select(where(is.numeric)) |>
  names()

numeric_cols <- numeric_cols[!str_detect(numeric_cols, "(^|_)id$|_id$|account_id")]

categorical_cols <- df |>
  select(where(~ is.character(.x) || is.factor(.x) || is.logical(.x))) |>
  select(where(~ dplyr::n_distinct(.x, na.rm = TRUE) >= 2 && dplyr::n_distinct(.x, na.rm = TRUE) <= 30)) |>
  names()

date_like_cols <- names(df)[str_detect(names(df), "(^|_)(date|year|month|time|created|updated)($|_)")]

angle_lines <- c(
  "# Story Angles",
  "",
  glue("Data file: `{data_file}`"),
  "",
  "Use this as the decision point before charting. The goal is to pick one strong LinkedIn-worthy story, not to visualize everything.",
  "",
  "## Candidate Angle 1: Biggest contrast",
  "",
  "- Look for the largest gap between categories, segments, regions, cohorts, or time periods.",
  "- Good chart forms: ranked bar chart, slope chart, highlight table, small multiples.",
  "- Useful fields to inspect:",
  paste0("  - Numeric: ", ifelse(length(numeric_cols) > 0, paste(numeric_cols, collapse = ", "), "none found")),
  paste0("  - Categorical: ", ifelse(length(categorical_cols) > 0, paste(categorical_cols, collapse = ", "), "none found")),
  "",
  "## Candidate Angle 2: Unexpected pattern",
  "",
  "- Look for outliers, reversals, long tails, or categories that break the assumed pattern.",
  "- Good chart forms: dot plot, distribution plot, annotated scatter, histogram with callouts.",
  "- Validation question: is the pattern robust or driven by missing data, duplicates, or tiny sample sizes?",
  "",
  "## Candidate Angle 3: Change over time",
  "",
  "- Look for inflection points, seasonality, acceleration, decline, or before/after shifts.",
  "- Good chart forms: annotated line chart, indexed line chart, calendar heatmap, area chart.",
  paste0("- Date-like fields to inspect: ", ifelse(length(date_like_cols) > 0, paste(date_like_cols, collapse = ", "), "none found")),
  "",
  "## Chosen Direction",
  "",
  "- Working headline:",
  "- Audience:",
  "- Why it matters:",
  "- Required validation checks:",
  "- Draft chart list:",
  "  - Chart 1:",
  "  - Chart 2:",
  "  - Chart 3:"
)

writeLines(angle_lines, here("reports", "story_angles.md"))

cli::cli_alert_success("Story-angle worksheet written to reports/story_angles.md")
