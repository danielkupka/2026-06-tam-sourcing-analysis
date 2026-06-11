# House style for LinkedIn-native ggplot charts.
# Inspired by Clay's clean product feel and z3tt-style editorial ggplot craft.

library(ggplot2)
library(scales)

clay_colors <- c(
  ink = "#171412",
  graphite = "#3B3631",
  smoke = "#776F66",
  grid = "#DED5C8",
  paper = "#FFFDF7",
  surface = "#F6EFE6",
  orange = "#FF6B35",
  coral = "#F05A5A",
  blue = "#2F6BFF",
  teal = "#00A6A6",
  green = "#1E9E6F",
  yellow = "#F3B73F",
  violet = "#7B61FF"
)

clay_palette <- c(
  clay_colors[["orange"]],
  clay_colors[["blue"]],
  clay_colors[["green"]],
  clay_colors[["yellow"]],
  clay_colors[["coral"]],
  clay_colors[["teal"]],
  clay_colors[["violet"]],
  clay_colors[["graphite"]]
)

linkedin_specs <- list(
  square = list(width = 1080, height = 1080),
  portrait = list(width = 1080, height = 1350)
)

theme_clay <- function(base_size = 18,
                       base_family = getOption("clay.font_family", "Arial"),
                       grid = c("y", "x", "both", "none")) {
  grid <- match.arg(grid)

  show_x_grid <- grid %in% c("x", "both")
  show_y_grid <- grid %in% c("y", "both")

  theme_minimal(base_size = base_size, base_family = base_family) +
    theme(
      text = element_text(color = clay_colors[["ink"]]),
      plot.background = element_rect(fill = clay_colors[["paper"]], color = NA),
      panel.background = element_rect(fill = clay_colors[["paper"]], color = NA),
      plot.margin = margin(34, 38, 32, 38),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      plot.title = element_text(
        size = rel(1.45),
        face = "bold",
        lineheight = 0.96,
        margin = margin(b = 10)
      ),
      plot.subtitle = element_text(
        size = rel(0.92),
        color = clay_colors[["graphite"]],
        lineheight = 1.18,
        margin = margin(b = 24)
      ),
      plot.caption = element_text(
        size = rel(0.62),
        color = clay_colors[["smoke"]],
        hjust = 0,
        margin = margin(t = 24)
      ),
      axis.title = element_blank(),
      axis.text = element_text(color = clay_colors[["smoke"]]),
      axis.text.x = element_text(margin = margin(t = 8)),
      axis.text.y = element_text(margin = margin(r = 8)),
      axis.ticks = element_blank(),
      panel.grid.major.x = if (show_x_grid) {
        element_line(color = clay_colors[["grid"]], linewidth = 0.35)
      } else {
        element_blank()
      },
      panel.grid.major.y = if (show_y_grid) {
        element_line(color = clay_colors[["grid"]], linewidth = 0.35)
      } else {
        element_blank()
      },
      panel.grid.minor = element_blank(),
      legend.position = "top",
      legend.title = element_blank(),
      legend.text = element_text(color = clay_colors[["graphite"]]),
      legend.key = element_rect(fill = clay_colors[["paper"]], color = NA),
      legend.spacing.x = unit(10, "pt"),
      strip.text = element_text(face = "bold", color = clay_colors[["ink"]]),
      strip.background = element_rect(fill = clay_colors[["surface"]], color = NA)
    )
}

scale_color_clay <- function(..., discrete = TRUE, reverse = FALSE) {
  values <- if (reverse) rev(clay_palette) else clay_palette

  if (discrete) {
    scale_color_manual(values = values, ...)
  } else {
    scale_color_gradientn(colors = values, ...)
  }
}

scale_colour_clay <- scale_color_clay

scale_fill_clay <- function(..., discrete = TRUE, reverse = FALSE) {
  values <- if (reverse) rev(clay_palette) else clay_palette

  if (discrete) {
    scale_fill_manual(values = values, ...)
  } else {
    scale_fill_gradientn(colors = values, ...)
  }
}

label_key_number <- function(x) {
  label_number(accuracy = 1, scale_cut = cut_short_scale())(x)
}

save_linkedin <- function(plot,
                          filename,
                          size = c("square", "portrait"),
                          dpi = 144,
                          bg = clay_colors[["paper"]]) {
  size <- match.arg(size)
  spec <- linkedin_specs[[size]]

  ggsave(
    filename = filename,
    plot = plot,
    width = spec$width,
    height = spec$height,
    units = "px",
    dpi = dpi,
    bg = bg,
    device = ragg::agg_png
  )

  invisible(filename)
}
