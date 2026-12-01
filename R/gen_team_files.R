source("R/create_ppl_page.R", local = TRUE)

profile_dirs <- c(main = "subsite/team", colab = "subsite/colab")
profiles <- team[team$team %in% names(profile_dirs), ]

for (i in seq_len(nrow(profiles))) {
  profile <- profiles[i, ]
  message(profile$who)
  file_name <- file.path(profile_dirs[[profile$team]], profile$file_name)
  create_ppl_page(profile$whois_full_name, profile$who, file_name)
}
