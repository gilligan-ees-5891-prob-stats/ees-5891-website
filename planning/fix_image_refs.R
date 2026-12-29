library(tidyverse)

find_image_refs <- function(file, force = TRUE) {
  img_file_regexp <-
    "!\\[(?<desc>[^\\]]*)\\]\\((?<img>[A-Za-z0-9_.\\- \\\\//]+)\\)"
  dest_base <- file.path("static", "files")
  trans_dic <- c(reading = "reading_asgts",
                 assignment = "homework_asgts",
                 homework_solutions = "homework_solutions",
                 handouts = "handouts",
                 labs = "lab_asgts",
                 lab_solutions = "lab_solutions")

  dir <- dirname(file)
  reldir <- dir |> str_replace_all("^(.*/)?content/", "")
  dest_cat <- ifelse(reldir %in% names(trans_dic), trans_dic[reldir],
                     reldir)
  dest_dir <- file.path(dest_base, dest_cat)
  if (FALSE) {
    dest_subdir <- str_replace_all(basename(file), "\\.Rmd", "")
    dest_dir <- file.path(dest_dir, dest_subdir)
  }
  text <- readr::read_file(file)
  images <- str_extract_all(text, img_file_regexp) |>
    flatten() |>
    unlist()
  img_files <- str_replace_all(images, img_file_regexp, "\\2")
  existing_files <- img_files |>
    keep(\(.x) file.exists(file.path(dir, .x)))
  missing_files <- setdiff(img_files, existing_files)
  if (length(missing_files) > 0) {
    warning("Missing image files: ",
            str_c(file.path(dir, missing_files), collapse = ", "))
  }
  target <- file.path(dest_dir, existing_files)
  missing_targets <- dirname(target) |> discard(dir.exists) |> unique()
  if (force && length(missing_targets) > 0) {
    walk(missing_targets, \(.x) dir.create(.x, recursive = TRUE))
  }
  file.copy(file.path(dir, img_files), target, recursive = FALSE,
            overwrite = TRUE)
}

fix_image_refs <- function(dirs) {
  for (d in dirs) {
    if (dir.exists(d)) {
      f <- list.files(d, pattern = "*.Rmd")
      if (length(f) > 0)
        message("files in ", d, ": [", str_c(f, collapse = ", "), "]")
        walk(file.path(d, f), find_image_refs)
    }
  }
}
