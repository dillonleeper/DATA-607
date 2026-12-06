# Final Project: Have Movie Posters Gotten Darker and Busier?

I measure the brightness, saturation, busyness and dominant colors of about 2,000 popular movie posters from 1980 to 2025. Then I test whether they changed over time and whether they differ by genre.

## Files

| File | What it does |
|---|---|
| `R/01_get_tmdb.R` | Gets movies, genres, IMDb IDs and poster paths from the TMDB API → `data/tmdb_movies.csv` |
| `R/02_download_posters.R` | Downloads poster images → `posters/` (not committed) |
| `R/03_poster_features.R` | Image processing + k-means on each poster → `data/poster_features.csv` |
| `final_project.qmd` | The analysis report. Reads the CSVs from GitHub and the ratings from IMDb |

## Reproducing

The report (`final_project.qmd`) runs on any computer with no API key, because it reads the saved CSVs from this repo and the ratings straight from IMDb.

To rebuild the data from scratch:

1. Get a free API key at <https://www.themoviedb.org/settings/api>.
2. Add `TMDB_API_KEY=your_key` to `~/.Renviron` (run `usethis::edit_r_environ()`), then restart R.
3. From the `final-project` folder, run the scripts in order:
   ```r
   source("R/01_get_tmdb.R")
   source("R/02_download_posters.R")
   source("R/03_poster_features.R")
   ```
4. Commit `data/` and render `final_project.qmd`.

Packages: tidyverse, httr2, jpeg, webp, farver, broom, knitr.
