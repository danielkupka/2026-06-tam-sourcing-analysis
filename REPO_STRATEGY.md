# Repository Strategy

Use two levels:

```text
Data Viz Workspace/
  ggplot-linkedin-template/        # reusable template repo
  2026-06-unzer-tam-sourcing/      # one concrete analysis project
  2026-07-next-analysis/           # another concrete analysis project
```

## Template Repo

The template repo contains reusable structure only:

- `START_HERE.md`
- `README.md`
- `scripts/`
- `theme/`
- `reports/report.qmd`
- `reports/project_brief.md`
- `environment.yml`
- `renv.lock`
- empty `data/` and `output/` folders with `.gitkeep`

It should not contain:

- raw CSVs
- generated chart PNGs
- generated HTML reports
- client-specific notes or sensitive data

## Analysis Project Repos

Each dataset or analysis gets its own project folder/repo.

Raw data goes into `data/raw/`, generated outputs go into `output/`, and working notes go into `reports/`.

## Recommended GitHub Setup

From the template folder:

```bash
cd ../ggplot-linkedin-template
git config user.name "YOUR NAME"
git config user.email "YOUR_EMAIL@example.com"
git commit -m "Initial reusable ggplot LinkedIn template"
```

Create a private GitHub repository for the reusable template:

```bash
gh repo create ggplot-linkedin-template --private --source . --push
```

For each new project, create a new repo from the template in GitHub, then clone it locally.

If GitHub CLI is not installed, create the repo in GitHub's web UI and add the remote manually:

```bash
git remote add origin https://github.com/YOUR-USER/ggplot-linkedin-template.git
git branch -M main
git push -u origin main
```

## Pulling Updates

When the template improves, pull updates inside the template repo:

```bash
cd ../ggplot-linkedin-template
git pull
```

For an existing analysis project, copy over specific reusable improvements intentionally, usually:

```text
scripts/
theme/
reports/report.qmd
START_HERE.md
README.md
environment.yml
renv.lock
```

Do not blindly overwrite project-specific files such as:

```text
reports/story_angles.md
reports/project_brief.md
data/
output/
```

## Starting A New Local Project

Create the project from the GitHub template in the GitHub UI, then clone it:

```bash
cd "D:/03 Data Science/01 Projekte"
git clone https://github.com/YOUR-USER/2026-07-new-analysis.git
```

Then open the cloned project in Positron, drop the CSV into `data/raw/`, and run:

```r
source("scripts/run_first_dataset.R")
```

## Privacy Rule

By default, Git should track reusable code and notes, not raw data or generated outputs.

Only publish chart images or data extracts after they have been reviewed and sanitized.
