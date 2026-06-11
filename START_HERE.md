# Start Here: Drop CSV -> Analysis -> Charts

This is the file to open when you add a new dataset.

For the repo/folder strategy, see [REPO_STRATEGY.md](REPO_STRATEGY.md).

## The Simple Workflow

1. Put your CSV in:

   ```text
   data/raw/
   ```

2. If there is more than one CSV in `data/raw/`, tell R which one to use:

   ```r
   Sys.setenv(DATA_FILE = "data/raw/your_dataset.csv")
   ```

3. Kick off the first analysis pass:

   ```r
   source("scripts/run_first_dataset.R")
   ```

4. Open the generated outputs:

   ```text
   output/profiles/profile_summary.txt
   reports/story_angles.md
   output/charts/draft_square.png
   output/charts/draft_portrait.png
   output/charts/sample_location_map_square.png
   output/reports/report.html
   ```

## What To Tell Codex After Dropping A CSV

Use this message:

```text
I added a CSV to data/raw/. Please run the first dataset pass, inspect the profile, propose 2-3 story angles, and create first draft LinkedIn-native charts.
```

For a specific chart, use this:

```text
I added a CSV to data/raw/. Please create a sample chart using [column name]. Keep it exploratory, not publication-ready.
```

For a map, use this:

```text
I added a CSV to data/raw/. Please create a sample location map from [location/address column], using 20 sampled rows. If there are no coordinates, use city-level matching first and tell me what could not be mapped.
```

If you do not know the column name yet, say:

```text
I added a CSV to data/raw/. Please inspect it, tell me which columns are useful, then create a quick exploratory analysis with one sample chart.
```

## What The Scripts Do

- `scripts/setup_environment.R`: installs the R packages.
- `scripts/run_first_dataset.R`: runs the standard first pass.
- `scripts/00_profile_data.R`: checks rows, columns, missingness, types, duplicates.
- `scripts/01_story_angles.R`: creates a worksheet for possible analysis angles.
- `scripts/02_make_charts.R`: creates generic first draft LinkedIn chart images.
- `scripts/03_sample_location_map.R`: creates a sample 20-row city-level location map when a location column exists.

## Where Things Go

- Raw data stays in `data/raw/`.
- Cleaned or enriched data goes in `data/processed/`.
- Data profile outputs go in `output/profiles/`.
- Chart PNGs go in `output/charts/`.
- Rendered reports go in `output/reports/`.
- Working notes and story decisions go in `reports/`.

## Important Notes

- The first pass is deliberately exploratory.
- Do not jump straight to a final chart before checking missingness and obvious data issues.
- If the dataset has addresses but no latitude/longitude, we need a geocoding step or a city-level approximation.
- If the dataset is account/company-level, maps should say "accounts" or "companies", not "people".
