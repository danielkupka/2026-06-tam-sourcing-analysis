resolve_data_file <- function(required = TRUE) {
  data_file <- Sys.getenv("DATA_FILE", unset = "")

  if (!identical(data_file, "")) {
    candidate <- data_file

    if (!fs::file_exists(candidate)) {
      candidate <- here::here(data_file)
    }

    if (!fs::file_exists(candidate)) {
      stop(glue::glue("DATA_FILE is set to '{data_file}', but that file does not exist."))
    }

    return(candidate)
  }

  csv_files <- fs::dir_ls(
    here::here("data", "raw"),
    regexp = "\\.csv$",
    recurse = FALSE,
    type = "file"
  )

  if (length(csv_files) == 0) {
    if (required) {
      stop("No CSV found in data/raw/. Add a CSV or set DATA_FILE to a CSV path.")
    }
    return(NA_character_)
  }

  if (length(csv_files) > 1) {
    file_list <- paste0("- ", fs::path_rel(csv_files, here::here()), collapse = "\n")
    stop(glue::glue(
      "Multiple CSV files found in data/raw/. Set DATA_FILE before running.\n\n{file_list}\n\nExample:\nSys.setenv(DATA_FILE = 'data/raw/your_dataset.csv')"
    ))
  }

  csv_files[[1]]
}

read_project_csv <- function(data_file = resolve_data_file()) {
  readr::read_csv(data_file, show_col_types = FALSE) |>
    janitor::clean_names()
}

pretty_column_name <- function(x) {
  tools::toTitleCase(gsub("_", " ", x))
}

short_file_label <- function(path, max_chars = 58) {
  label <- basename(path)

  if (nchar(label) <= max_chars) {
    return(label)
  }

  paste0(substr(label, 1, max_chars - 3), "...")
}
