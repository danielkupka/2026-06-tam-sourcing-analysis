library(here)
library(fs)
library(cli)

source(here("scripts", "_dataset.R"))

find_quarto <- function() {
  path_quarto <- Sys.which("quarto")

  if (nzchar(path_quarto)) {
    return(path_quarto)
  }

  candidates <- c(
    "C:/Program Files/Positron/resources/app/quarto/bin/quarto.exe",
    "C:/Program Files/RStudio/resources/app/bin/quarto/bin/quarto.exe"
  )

  existing <- candidates[fs::file_exists(candidates)]

  if (length(existing) > 0) {
    existing[[1]]
  } else {
    ""
  }
}

data_file <- resolve_data_file()
data_file_rel <- fs::path_rel(data_file, here())

cli::cli_h1("First dataset run")
cli::cli_alert_info("Using {.file {data_file_rel}}")

source(here("scripts", "00_profile_data.R"))
source(here("scripts", "01_story_angles.R"))
source(here("scripts", "02_make_charts.R"))

tryCatch(
  source(here("scripts", "03_sample_location_map.R")),
  error = function(e) {
    cli::cli_alert_info("Sample location map skipped: {conditionMessage(e)}")
  }
)

quarto_bin <- find_quarto()

if (nzchar(quarto_bin)) {
  report_input <- fs::path_rel(here("reports", "report.qmd"), here())
  report_output_dir <- "../output/reports"
  report_output <- here("output", "reports", "report.html")

  render_status <- system2(
    quarto_bin,
    args = c(
      "render",
      report_input,
      "--output-dir",
      report_output_dir
    )
  )

  if (fs::file_exists(report_output)) {
    cli::cli_alert_success("Report rendered to output/reports/")
  } else {
    cli::cli_alert_warning("Quarto render failed. The profile, story worksheet, and charts were still generated.")
  }
} else {
  cli::cli_alert_info("Quarto CLI was not found on PATH, so the HTML report was not rendered.")
}

cli::cli_alert_success("First dataset run complete.")
