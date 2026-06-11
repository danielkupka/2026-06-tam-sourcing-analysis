# Raw Data

Drop source CSV files here.

For the simplest run, keep exactly one CSV in this folder and run:

```r
source("scripts/run_first_dataset.R")
```

If this folder contains more than one CSV, choose the active dataset first:

```r
Sys.setenv(DATA_FILE = "data/raw/your_dataset.csv")
source("scripts/run_first_dataset.R")
```

Keep raw files unchanged. Put cleaned or joined files in `data/processed/`.
