load("data/bg_df_data.RData")
source("R/resume_fun.R", local = TRUE)

create_ppl_page <- function(whois_full_name, whois, file_name) {
  profile_path <- paste0(file_name, ".qmd")
  description <- paste0(
    "description: 'Academic CV, research experience and publications of ",
    gsub("'", "''", whois_full_name, fixed = TRUE), " at BioGenies.'"
  )
  curated <- character()
  if (file.exists(profile_path)) {
    old_lines <- readLines(profile_path, encoding = "UTF-8", warn = FALSE)
    header_end <- match("---", old_lines[-1])
    if (identical(old_lines[1], "---") && !is.na(header_end)) {
      old_header <- old_lines[seq_len(header_end)]
      old_description <- grep("^description:", old_header, value = TRUE)
      if (length(old_description)) description <- old_description
      curated <- grep("^(profile-image|related-news):", old_header, value = TRUE)
    }
  }

  qmd_header <- c(
    "---",
    paste0("title: '", gsub("'", "''", whois_full_name, fixed = TRUE), "'"),
    description,
    "body-classes: researcher-profile",
    curated,
    "sidebar: false",
    "format:",
    "  html:",
    "    grid:",
    "      sidebar-width: 0px",
    "      body-width: 1050px",
    "      margin-width: 220px",
    "      gutter-width: 1.5rem",
    "knitr:",
    "  opts_chunk:",
    "    out.width: '95%'",
    "---",
    "",
    "```{r, echo=FALSE, message=FALSE, include=FALSE}",
    "load('../../data/bg_df_data.RData')",
    paste0("whois <- ", encodeString(whois, quote = '"')),
    "source('../../R/resume_fun.R')",
    "openalex_id <- basic_info(whois)$openalex_id",
    "library(fontawesome)",
    "```"
  )

  section <- function(title, body) {
    c("", paste("##", title), "", body)
  }
  chunk <- function(code, options = "") {
    c(paste0("```{r, echo=FALSE, message=FALSE", options, "}"), code, "```")
  }

  info <- basic_info(whois)
  contact <- stringr::str_flatten(contact_info(whois)$new_col)
  activities <- full_df$cat[which(full_df$who == whois)]

  profile_text <- c(
    qmd_header,
    if (nzchar(cv_text(info$bio))) {
      section("Biography", "`r stringr::str_flatten(basic_info(whois)$bio)`")
    },
    if (nzchar(contact)) section("Contact", sub("\n$", "", contact)),
    if ("research stays" %in% activities) section("Research stays", chunk("research_stay(whois)")),
    if ("employment" %in% activities) section("Experience", chunk("work(whois)")),
    if ("education" %in% activities) section("Education", chunk("education_panel(whois)")),
    if ("conferences" %in% activities) {
      section("Conferences, workshops and training", chunk("conf_work(whois)"))
    },
    if (nzchar(trimws(cv_text(info$openalex_id)))) {
      section("Publications", chunk("pubs(whois, openalex_id)", ", error=FALSE, warning=FALSE"))
    },
    if (nrow(other_act(whois))) {
      section("Other activities", "`r stringr::str_flatten(other_act(whois)$new_col)`")
    }
  )
  write_lines(profile_text, file = profile_path)
}
