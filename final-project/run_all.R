# run_all.R
# Start here. Open final-project.Rproj in RStudio, then run this file
# one section at a time (put your cursor in a section and press Ctrl+Alt+T),
# or all at once with Ctrl+Shift+S.

# --- 0. Packages ----------------------------------------------------------
needed  <- c("tidyverse", "httr2", "jpeg", "webp", "farver", "broom", "knitr", "usethis")
missing <- needed[!needed %in% rownames(installed.packages())]
if (length(missing) > 0) install.packages(missing)

# --- 1. Check the TMDB API key -------------------------------------------
# If this stops with an error:
#   usethis::edit_r_environ()   -> add a line TMDB_API_KEY=your_key
#   save, then Session > Restart R, and run this again.
if (!nzchar(Sys.getenv("TMDB_API_KEY"))) {
  stop("TMDB_API_KEY not found. Run usethis::edit_r_environ(), add your key, restart R.")
}
message("API key found.")

# --- 2. Get movies from TMDB (about 5-10 minutes) ------------------------
source("R/01_get_tmdb.R")

# --- 3. Download posters (about 5-10 minutes) ----------------------------
source("R/02_download_posters.R")

# --- 4. Measure each poster (about 5-15 minutes) -------------------------
source("R/03_poster_features.R")

# --- 5. Build the report --------------------------------------------------
# The report reads the data from GitHub, so commit and push data/ first.
# Then open final_project.qmd and click Render.
message("Done! Commit and push the data/ folder, then render final_project.qmd.")
