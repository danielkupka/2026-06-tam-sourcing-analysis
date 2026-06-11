required_packages <- c(
  "tidyverse",
  "janitor",
  "skimr",
  "here",
  "fs",
  "glue",
  "cli",
  "ragg",
  "showtext",
  "systemfonts",
  "ggtext",
  "ggrepel",
  "ggforce",
  "gghighlight",
  "patchwork",
  "cowplot",
  "scales",
  "colorspace",
  "lubridate",
  "maps",
  "knitr",
  "rmarkdown",
  "broom",
  "renv"
)

installed <- rownames(installed.packages())
missing <- setdiff(required_packages, installed)

if (length(missing) > 0) {
  install.packages(missing, repos = "https://cloud.r-project.org")
}

if (requireNamespace("renv", quietly = TRUE)) {
  if (!file.exists("renv.lock")) {
    renv::snapshot(prompt = FALSE)
  }
}

message("R environment setup complete.")
