# LinkedIn-Native ggplot Analysis Template

New here? Start with [START_HERE.md](START_HERE.md). For the repo/folder strategy, see [REPO_STRATEGY.md](REPO_STRATEGY.md).

This repo is a reusable scaffold for data projects that should produce:

- a working HTML report for iteration and review
- polished standalone chart images built for LinkedIn from the start
- a repeatable data sanity/profiling step before storytelling
- a reusable ggplot house style inspired by Cedric Scherer's ggplot work and Clay's clean product aesthetic

## Core Decisions

### Visualization stack

Use R and ggplot2 as the primary visualization stack.

This gives us the best fit for publication-grade charts, layered annotation, custom themes, and the kind of expressive but controlled visual work seen in z3tt/Cedric Scherer's TidyTuesday examples.

### Primary artifact

The primary publishable artifact is a set of standalone, LinkedIn-native chart objects:

- square: 1080 x 1080 px
- portrait: 1080 x 1350 px
- one key idea per image
- large type, sparse labels, phone-readable annotations
- chart files exported to `output/charts/`

### Working artifact

The working artifact is a Quarto HTML report in `reports/report.qmd`.

The report should hold the analysis trail, validation notes, key findings, and embedded charts. The LinkedIn exports are the final visual objects.

## Project Loop

1. Drop one or more CSV files into `data/raw/`.
2. Run `scripts/00_profile_data.R` to check types, missing values, ranges, duplicates, and obvious data quality issues.
3. Run or update `scripts/01_story_angles.R` to propose 2-3 possible story angles.
4. Choose one angle.
5. Draft charts in `scripts/02_make_charts.R` using `theme/clay_ggplot.R`.
6. Review the chart objects as LinkedIn images, not desktop report charts.
7. Refine annotations, hierarchy, and density.
8. Export final images and render the report.

## Folder Structure

```text
data/
  raw/             # original CSVs or source extracts
  processed/       # cleaned/intermediate data
output/
  charts/          # LinkedIn-native PNG exports
  profiles/        # data profiling outputs
  reports/         # rendered report outputs
reports/
  report.qmd       # working analysis report
scripts/
  00_profile_data.R
  01_story_angles.R
  02_make_charts.R
  03_sample_location_map.R
  run_first_dataset.R
  setup_environment.R
theme/
  clay_ggplot.R    # house style, palette, export helpers
```

## Environment

Create the environment with:

```bash
conda env create -f environment.yml
conda activate linkedin-ggplot-viz
```

If you prefer plain R package management in Positron:

```r
source("scripts/setup_environment.R")
```

That installs the required R packages and snapshots them with `renv` when available.

## Running The Template

From the project root:

```r
source("scripts/run_first_dataset.R")
```

This runs the first full pass:

- resolves the active CSV in `data/raw/`
- profiles the data
- writes the story-angle worksheet
- exports first draft LinkedIn chart images
- renders the report when Quarto is available on PATH

You can also run each step manually:

```r
source("scripts/00_profile_data.R")
source("scripts/01_story_angles.R")
source("scripts/02_make_charts.R")
```

If `data/raw/` contains multiple CSV files, choose one explicitly:

```r
Sys.setenv(DATA_FILE = "data/raw/your_dataset.csv")
source("scripts/run_first_dataset.R")
```

Render the report:

```bash
quarto render reports/report.qmd --output-dir output/reports
```

## Style Direction

The house style aims for:

- warm off-white surfaces instead of pure white
- deep ink text with restrained gridlines
- high-contrast accent colors used sparingly
- large titles and direct subtitles
- annotations that explain the finding, not the chart mechanics
- enough whitespace for phone readability
- chart dimensions chosen before the analysis gets too dense

References:

- z3tt/Cedric Scherer: https://github.com/z3tt
- z3tt TidyTuesday: https://github.com/z3tt/TidyTuesday
- Clay: https://www.clay.com/
