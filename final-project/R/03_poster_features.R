# 03_poster_features.R
# Turn each poster image into numbers.
#
# A JPEG read into R is a 3-D array: height x width x 3 (red, green, blue),
# each value between 0 and 1. From that array I measure:
#
#   brightness     average luminance (how light the poster is), 0-1
#   saturation     average HSV saturation (how vivid the colors are), 0-1
#   edge_density   share of pixels sitting on a sharp edge (Sobel filter) -
#                  a busy poster with lots of faces, text and objects has more
#   mean_gradient  average edge strength (same idea, no cut-off needed)
#   n_colors       number of distinct colors, after rounding each channel
#                  to 8 levels, that cover at least 0.1% of the poster
#   color1-3       the 3 dominant colors from k-means clustering (k = 5),
#                  with the share of the poster each one covers
#
# Run from the final-project folder after 02_download_posters.R.
# Output: data/poster_features.csv

library(tidyverse)
library(jpeg)
library(farver)

# --- Helpers --------------------------------------------------------------

read_poster <- function(file) {
  # TMDB sends a few posters as WebP even though the URL ends in .jpg,
  # so check the file's first bytes: WebP files start with "RIFF"
  is_webp <- identical(rawToChar(readBin(file, "raw", 4)), "RIFF")
  img <- if (is_webp) webp::read_webp(file) else readJPEG(file)
  # A few posters are saved in grayscale (2-D); copy that into 3 channels
  if (length(dim(img)) == 2) img <- array(img, c(dim(img), 3))
  img[, , 1:3]
}

# Sobel filter: compares each pixel with its neighbours left/right (gx) and
# above/below (gy). Big differences mean an edge.
sobel_magnitude <- function(gray) {
  h <- nrow(gray); w <- ncol(gray)
  r <- 2:(h - 1); c <- 2:(w - 1)
  gx <- (gray[r - 1, c + 1] + 2 * gray[r, c + 1] + gray[r + 1, c + 1]) -
        (gray[r - 1, c - 1] + 2 * gray[r, c - 1] + gray[r + 1, c - 1])
  gy <- (gray[r + 1, c - 1] + 2 * gray[r + 1, c] + gray[r + 1, c + 1]) -
        (gray[r - 1, c - 1] + 2 * gray[r - 1, c] + gray[r - 1, c + 1])
  sqrt(gx^2 + gy^2)
}

poster_features <- function(file, k = 5, edge_cutoff = 0.5) {
  img <- read_poster(file)
  R <- img[, , 1]; G <- img[, , 2]; B <- img[, , 3]

  # Brightness: standard luminance weights (the eye sees green as brightest)
  gray <- 0.2126 * R + 0.7152 * G + 0.0722 * B

  # Saturation (HSV): (max - min) / max for each pixel
  mx <- pmax(R, G, B); mn <- pmin(R, G, B)
  sat <- ifelse(mx > 0, (mx - mn) / mx, 0)

  # Edges
  mag <- sobel_magnitude(gray)

  # Distinct colors: round each channel to 8 levels -> 512 possible colors
  bins   <- floor(R * 7.999) * 64 + floor(G * 7.999) * 8 + floor(B * 7.999)
  shares <- tabulate(bins + 1, nbins = 512) / length(bins)

  # Dominant colors: k-means on a random sample of 4,000 pixels.
  # Clustering in Lab color space, where distance matches how different
  # two colors look to a person, works better than raw RGB.
  pixels <- cbind(as.vector(R), as.vector(G), as.vector(B)) * 255
  set.seed(607)
  pixels <- pixels[sample(nrow(pixels), min(4000, nrow(pixels))), ]
  lab    <- convert_colour(pixels, from = "rgb", to = "lab")
  # A nearly blank poster may have fewer than k distinct colors
  k      <- min(k, nrow(unique(round(lab))))
  km     <- kmeans(lab, centers = k, nstart = 3, iter.max = 30)
  hexes  <- encode_colour(km$centers, from = "lab")
  share  <- as.numeric(table(factor(km$cluster, levels = 1:k))) / nrow(lab)
  # Top 3 colors by share (NA if the poster has fewer than 3)
  top    <- order(share, decreasing = TRUE)[1:3]

  tibble(
    brightness    = mean(gray),
    saturation    = mean(sat),
    edge_density  = mean(mag > edge_cutoff),
    mean_gradient = mean(mag),
    n_colors      = sum(shares >= 0.001),
    color1 = hexes[top[1]], color1_share = share[top[1]],
    color2 = hexes[top[2]], color2_share = share[top[2]],
    color3 = hexes[top[3]], color3_share = share[top[3]]
  )
}

# --- Run on every poster --------------------------------------------------

files <- list.files("posters", pattern = "\\.jpg$", full.names = TRUE)
message("Measuring ", length(files), " posters...")

safe_features <- possibly(poster_features, otherwise = NULL)

features <- map(files, safe_features, .progress = TRUE) |>
  set_names(str_remove(basename(files), "\\.jpg$")) |>
  compact() |>
  list_rbind(names_to = "tmdb_id") |>
  mutate(tmdb_id = as.integer(tmdb_id))

message(length(files) - nrow(features), " posters could not be read")

write_csv(features, "data/poster_features.csv")
message("Saved data/poster_features.csv (", nrow(features), " rows)")
