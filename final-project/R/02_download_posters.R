# 02_download_posters.R
# Download each movie's poster from TMDB's image server (no API key needed).
# w342 = 342 pixels wide: enough detail to measure edges, small enough to
# process 2,000 of them quickly. Posters are saved to posters/ (not committed
# to GitHub - only the measurements in data/poster_features.csv are).
#
# Run from the final-project folder after 01_get_tmdb.R.

library(tidyverse)

movies <- read_csv("data/tmdb_movies.csv", show_col_types = FALSE) |>
  filter(!is.na(poster_path))

dir.create("posters", showWarnings = FALSE)

download_poster <- function(id, path) {
  dest <- file.path("posters", paste0(id, ".jpg"))
  if (file.exists(dest)) return(invisible(TRUE))   # skip ones we already have
  url <- paste0("https://image.tmdb.org/t/p/w342", path)
  ok <- tryCatch({
    download.file(url, dest, mode = "wb", quiet = TRUE)
    TRUE
  }, error = function(e) FALSE)
  Sys.sleep(0.05)
  invisible(ok)
}

walk2(movies$tmdb_id, movies$poster_path, download_poster, .progress = TRUE)
message(length(list.files("posters")), " posters in posters/")
