# 01_get_tmdb.R
# Step 1 (Obtain): pull ~2,070 popular movies from the TMDB API, 1980-2025.
#
# For each release year I ask TMDB's /discover endpoint for the movies with
# the most votes (a steadier measure of "popular" than TMDB's popularity
# score, which follows what is trending this week), keep the top 45, then
# call /movie/{id} to get each film's IMDb ID, genres and poster path.
#
# Needs a free TMDB API key saved in ~/.Renviron as:
#   TMDB_API_KEY=your_key_here
# Run from the final-project folder. Output: data/tmdb_movies.csv

library(tidyverse)
library(httr2)

api_key <- Sys.getenv("TMDB_API_KEY")
if (!nzchar(api_key)) {
  stop("No TMDB_API_KEY found. Add it to ~/.Renviron and restart R.")
}

years          <- 1980:2025
movies_per_yr  <- 45

# One helper for every TMDB call: adds the key, stays under TMDB's rate
# limit, and retries if a request fails.
tmdb_get <- function(path, ...) {
  request("https://api.themoviedb.org/3") |>
    req_url_path_append(path) |>
    req_url_query(api_key = api_key, ...) |>
    req_throttle(capacity = 30, fill_time_s = 1) |>
    req_retry(max_tries = 4) |>
    req_perform() |>
    resp_body_json()
}

# --- 1. Top movies per year ---------------------------------------------
# English-language films only, so the posters come from one market and
# the comparison over time is apples to apples.
discover_year <- function(yr) {
  pages <- 1:ceiling(movies_per_yr / 20)
  map(pages, \(p) tmdb_get("discover/movie",
                           primary_release_year = yr,
                           sort_by              = "vote_count.desc",
                           with_original_language = "en",
                           include_adult        = "false",
                           page                 = p)$results) |>
    list_flatten() |>
    head(movies_per_yr) |>
    map_dfr(\(m) tibble(tmdb_id = m$id, year = yr))
}

message("Finding top movies for each year...")
movie_ids <- map_dfr(years, discover_year, .progress = TRUE)

# --- 2. Details for each movie ------------------------------------------
get_details <- function(id) {
  d <- tmdb_get(paste0("movie/", id))
  tibble(
    tmdb_id      = d$id,
    imdb_id      = d$imdb_id %||% NA_character_,
    title        = d$title,
    release_date = d$release_date,
    # TMDB lists genres in order of importance; keep them all, "|" separated
    genres       = paste(map_chr(d$genres, "name"), collapse = "|"),
    poster_path  = d$poster_path %||% NA_character_,
    tmdb_votes   = d$vote_count
  )
}

message("Getting details for ", nrow(movie_ids), " movies...")
movies <- map_dfr(movie_ids$tmdb_id, get_details, .progress = TRUE)

dir.create("data", showWarnings = FALSE)
write_csv(movies, "data/tmdb_movies.csv")
message("Saved data/tmdb_movies.csv (", nrow(movies), " rows)")
