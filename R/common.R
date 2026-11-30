library(dplyr)
library(httr2)
library(jsonlite)
library(purrr)
library(readr)
library(stringr)
library(tibble)
library(xml2)

TEAM_LOGINS <- c(
  "Gabriel Becker" = "gabembecker",
  "Kylie Bemis" = "kuwisdelu",
  "Mikael Jagan" = "jaganmn2",
  "Jeroen Ooms" = "jeroenooms",
  "Michael Chirico" = "michaelchirico4",
  "Mossa Reimert" = "cgmossa",
  "Kevin Ushey" = "kevinushey",
  "Lluís Revilla" = "lluis.revilla",
  "Ivan Krylov" = "ikrylov"
)

CORE_LOGINS <- c(
  "sarkar" = "deepayan.sarkar",
  "turner" = "ht",
  "jagan" = "jaganmn2",
  "chambers" = "jmc",
  "hornik" = "Kurt.Hornik",
  "lawrence" = "lawremi",
  "ligges" = "ligges",
  "tierney" = "luke",
  "maechler" = "maechler",
  "plummer" = "martyn.plummer",
  "murrell" = "paul",
  "dalgaard" = "pd.mes",
  "ripley" = "ripley",
  "meyer" = "seb.meyer",
  "urbanek" = "simon.urbanek",
  "lumley" = "thomas.lumley"
)

TRIAGE_CATEGORIES <- c(
  "Major patches",
  "Minor patches",
  "Recommended closures",
  "Needs more information",
  "Needs core developer discussion"
)

PATCH_PRIORITIES <- paste0("P", 1:5)

PATCH_PRIORITY_DESCRIPTIONS <- c(
  P1 = paste("These patches address critical issues and require attention",
             "from R Core as soon as possible, ahead of other R project work."),
  P2 = paste("These are the most important or urgent regular patches from",
             "the Triage Team and should be prioritised before others below."),
  P3 = "These Triage Team patches should be looked at next.",
  P4 = "These Triage Team patches can wait their turn.",
  P5 = "These patches have not yet been prioritised."
)

PATCH_CATEGORIES <- c("major", "minor", "input_requested")

BUGZILLA_URL <- "https://bugs.r-project.org/show_bug.cgi?id="

BUGZILLA_API <- "https://bugs.r-project.org/rest/"

read_contribs <- function(contribs_dir) {
  paths <- list.files(contribs_dir, pattern = "\\.csv$", full.names = TRUE)
  
  map_dfr(paths, read_csv, col_types = cols(.default = col_character())) |>
    mutate(
      bug_id = as.integer(bug_id),
      resolution = trimws(resolution),
      resolution = if_else(resolution == "---", "", resolution)
    ) |>
    arrange(bug_id, desc(changeddate)) |>
    distinct(bug_id, .keep_all = TRUE)
}

bugzilla_cache_path <- function(bug_id, cache_dir) {
  file.path(cache_dir, paste0(bug_id, ".json"))
}

read_bugzilla_cache <- function(bug_id, changed, cache_dir) {
  path <- bugzilla_cache_path(bug_id, cache_dir)
  
  if (!file.exists(path)) return(NULL)
  
  cached <- read_json(path, simplifyVector = FALSE)
  
  if (!identical(cached$source_changed, changed)) return(NULL)
  
  cached
}

write_bugzilla_cache <- function(x, bug_id, changed, cache_dir) {
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
  
  x$source_changed <- changed
  
  write_json(
    x,
    bugzilla_cache_path(bug_id, cache_dir),
    auto_unbox = TRUE,
    pretty = TRUE
  )
  
  invisible(x)
}

bugzilla_get <- function(path) {
  request(paste0(BUGZILLA_API, path)) |>
    req_headers(Accept = "application/json") |>
    req_retry(max_tries = 3) |>
    req_perform() |>
    resp_body_json(simplifyVector = FALSE)
}

fetch_bugzilla_bug <- function(bug_id) {
  message("Fetching Bug ", bug_id, " from Bugzilla API")
  
  list(
    bug = bugzilla_get(paste0("bug/", bug_id)),
    comments = bugzilla_get(paste0("bug/", bug_id, "/comment")),
    attachments = bugzilla_get(paste0("bug/", bug_id, "/attachment"))
  )
}

get_bugzilla_bug <- function(bug_id, changed,
                             cache_dir = "data/bugzilla-cache") {
  cached <- read_bugzilla_cache(bug_id, changed, cache_dir)
  
  if (!is.null(cached)) {
    message("Using cached Bugzilla data for Bug ", bug_id)
    return(cached)
  }
  
  result <- fetch_bugzilla_bug(bug_id)
  
  write_bugzilla_cache(
    result,
    bug_id,
    changed,
    cache_dir
  )
  
  result
}

node_text <- function(node, xpath) {
  value <- xml2::xml_text(xml_find_first(node, xpath), trim = TRUE)
  if (is.na(value)) "" else value
}

find_data_dir <- function(root, name) {
  direct <- file.path(root, name)
  if (dir.exists(direct)) return(direct)
  
  candidates <- list.dirs(root, recursive = TRUE, full.names = TRUE)
  candidates <- candidates[basename(candidates) == name]
  
  if (length(candidates) != 1) {
    stop("Could not uniquely locate '", name, "' under ", root, ".")
  }
  
  candidates[[1]]
}

parse_comments <- function(bug) {
  nodes <- xml_find_all(bug, "./long_desc")
  
  map_dfr(nodes, function(node) {
    tibble(
      comment_id = node_text(node, "./commentid"),
      comment_count = suppressWarnings(
        as.integer(node_text(node, "./comment_count"))
      ),
      who = node_text(node, "./who"),
      date = node_text(node, "./bug_when"),
      text = node_text(node, "./thetext")
    )
  })
}

decode_attachment <- function(node, max_chars = 20000) {
  data <- node_text(node, "./data")
  if (!nzchar(data)) return("")
  
  decoded <- tryCatch(
    rawToChar(jsonlite::base64_dec(gsub("\\s+", "", data))),
    error = function(e) ""
  )
  
  if (nchar(decoded) > max_chars) {
    decoded <- paste0(substr(decoded, 1, max_chars), "\n[attachment truncated]")
  }
  
  decoded
}

parse_attachments <- function(bug) {
  nodes <- xml_find_all(bug, "./attachment")
  
  if (length(nodes) == 0) {
    return(tibble(
      attachment_id = character(),
      date = character(),
      description = character(),
      filename = character(),
      type = character(),
      attacher = character(),
      content = character()
    ))
  }
  
  map_dfr(nodes, function(node) {
    tibble(
      attachment_id = node_text(node, "./attachid"),
      date = node_text(node, "./date"),
      description = node_text(node, "./desc"),
      filename = node_text(node, "./filename"),
      type = node_text(node, "./type"),
      attacher = node_text(node, "./attacher"),
      content = decode_attachment(node)
    )
  })
}

read_bug_xml <- function(path) {
  raw <- readBin(path, "raw", n = file.info(path)$size)
  
  text <- iconv(
    rawToChar(raw),
    from = "UTF-8",
    to = "UTF-8",
    sub = "\uFFFD"
  )
  
  read_xml(text, options = c("RECOVER", "NOERROR", "NOWARNING"))
}

parse_bug <- function(path) {
  doc <- read_bug_xml(path)
  bug <- xml_find_first(doc, ".//bug")
  
  if (inherits(bug, "xml_missing")) {
    stop("No <bug> element in ", path)
  }
  
  comments <- parse_comments(bug)
  attachments <- parse_attachments(bug)
  
  list(
    bug_id = as.integer(node_text(bug, "./bug_id")),
    summary = node_text(bug, "./short_desc"),
    component = node_text(bug, "./component"),
    status = node_text(bug, "./bug_status"),
    resolution = node_text(bug, "./resolution"),
    reporter = node_text(bug, "./reporter"),
    importance = node_text(bug, "./priority"),
    cc = xml2::xml_text(xml_find_all(bug, "./cc"), trim = TRUE),
    changed = node_text(bug, "./delta_ts"),
    comments = comments,
    attachments = attachments
  )
}

bug_xml_is_current <- function(bug, changed) {
  identical(bug$changed, changed)
}

format_bugzilla_date <- function(x) {
  if (!nzchar(x)) return("")
  
  x <- as.POSIXct(
    x,
    format = "%Y-%m-%dT%H:%M:%SZ",
    tz = "UTC"
  )
  
  format(x, "%Y-%m-%d %H:%M:%S +0000", tz = "UTC")
}

parse_api_comments <- function(x, bug_id) {
  comments <- x$comments$bugs[[as.character(bug_id)]]$comments
  
  if (length(comments) == 0) {
    return(tibble(
      comment_id = character(),
      comment_count = integer(),
      who = character(),
      date = character(),
      text = character()
    ))
  }
  
  map_dfr(comments, function(comment) {
    tibble(
      comment_id = as.character(comment$id),
      comment_count = as.integer(comment$count),
      who = comment$creator,
      date = format_bugzilla_date(comment$creation_time),
      text = comment$text
    )
  })
}

parse_api_attachments <- function(x, bug_id, max_chars = 20000) {
  attachments <- x$attachments$bugs[[as.character(bug_id)]]
  
  if (length(attachments) == 0) {
    return(tibble(
      attachment_id = character(),
      date = character(),
      description = character(),
      filename = character(),
      type = character(),
      attacher = character(),
      content = character()
    ))
  }
  
  map_dfr(attachments, function(attachment) {
    content <- tryCatch(
      rawToChar(base64_dec(attachment$data)),
      error = function(e) ""
    )
    
    if (nchar(content) > max_chars) {
      content <- paste0(
        substr(content, 1, max_chars),
        "\n[attachment truncated]"
      )
    }
    
    tibble(
      attachment_id = as.character(attachment$id),
      date = format_bugzilla_date(attachment$creation_time),
      description = attachment$summary,
      filename = attachment$file_name,
      type = attachment$content_type,
      attacher = attachment$creator,
      content = content
    )
  })
}

parse_api_bug <- function(x, bug_id) {
  bug <- x$bug$bugs[[1]]
  
  list(
    bug_id = bug$id,
    summary = bug$summary,
    component = bug$component,
    status = bug$status,
    resolution = bug$resolution,
    reporter = bug$creator,
    importance = bug$priority %||% "P5",
    cc = unlist(bug$cc %||% character(), use.names = FALSE),
    changed = format_bugzilla_date(bug$last_change_time),
    comments = parse_api_comments(x, bug_id),
    attachments = parse_api_attachments(x, bug_id)
  )
}

load_current_bug <- function(row, bugs_dir,
                             cache_dir = "data/bugzilla-cache") {
  bug_id <- row$bug_id
  changed <- row$changeddate
  path <- file.path(bugs_dir, paste0(bug_id, ".xml"))
  
  bug <- NULL
  
  if (file.exists(path)) {
    bug <- tryCatch(
      parse_bug(path),
      error = function(e) NULL
    )
  }
  
  if (is.null(bug) || !identical(bug$changed, changed)) {
    api <- get_bugzilla_bug(
      bug_id,
      changed,
      cache_dir = cache_dir
    )
    bug <- parse_api_bug(api, bug_id)
  }
  
  # Current metadata comes from contribs, not XML/API.
  bug$summary <- row$short_desc
  bug$component <- row$component
  bug$status <- row$bug_status
  bug$resolution <- row$resolution
  bug$changed <- row$changeddate
  
  bug
}

clean_bugzilla_cache <- function(cache_dir, keep_ids) {
  if (!dir.exists(cache_dir)) return(invisible())
  
  paths <- list.files(
    cache_dir,
    pattern = "\\.json$",
    full.names = TRUE
  )
  
  if (length(paths) == 0) return(invisible())
  
  cached_ids <- tools::file_path_sans_ext(basename(paths))
  remove <- !cached_ids %in% as.character(keep_ids)
  
  if (any(remove)) {
    message("Removing ", sum(remove), " unused Bugzilla cache entries.")
    unlink(paths[remove])
  }
  
  invisible()
}

build_current_bugs <- function(index, bugs_dir,
                               cache_dir = "data/bugzilla-cache") {
  bugs <- list()
  n_triaged <- 0L
  n_team_reporter <- 0L
  n_missing_xml <- 0L
  fallback <- logical(nrow(index))
  
  for (i in seq_len(nrow(index))) {
    row <- index[i, ]
    bug_id <- row$bug_id
    path <- file.path(bugs_dir, paste0(bug_id, ".xml"))
    is_triaged <- row$bug_status == "TRIAGED"
    
    if (!file.exists(path)) {
      n_missing_xml <- n_missing_xml + 1L
      fallback[i] <- TRUE
      
      bug <- load_current_bug(row, bugs_dir, cache_dir)
      
      if (is_triaged) {
        n_triaged <- n_triaged + 1L
        bugs[[length(bugs) + 1L]] <- bug
      } else if (bug$reporter %in% TEAM_LOGINS) {
        n_team_reporter <- n_team_reporter + 1L
        bugs[[length(bugs) + 1L]] <- bug
      }
      
      next
    }
    
    bug <- tryCatch(
      parse_bug(path),
      error = function(e) {
        warning(
          "Could not parse ", basename(path), ": ",
          conditionMessage(e)
        )
        NULL
      }
    )
    
    if (is_triaged) {
      n_triaged <- n_triaged + 1L
      
      if (is.null(bug) || !identical(bug$changed, row$changeddate)) {
        fallback[i] <- TRUE
        bug <- load_current_bug(row, bugs_dir, cache_dir)
      } else {
        bug$status <- row$bug_status
        bug$resolution <- row$resolution
      }
      
      bugs[[length(bugs) + 1L]] <- bug
      next
    }
    
    # For the additional-patches list, the reporter must be a
    # Triage Team member. Reporter is immutable, so stale XML is
    # sufficient for making this decision.
    if (is.null(bug)) {
      fallback[i] <- TRUE
      bug <- load_current_bug(row, bugs_dir, cache_dir)
      
      if (!bug$reporter %in% TEAM_LOGINS) {
        next
      }
    } else if (!bug$reporter %in% TEAM_LOGINS) {
      next
    }
    
    n_team_reporter <- n_team_reporter + 1L
    
    if (!identical(bug$changed, row$changeddate)) {
      fallback[i] <- TRUE
      bug <- load_current_bug(row, bugs_dir, cache_dir)
    } else {
      bug$status <- row$bug_status
      bug$resolution <- row$resolution
    }
    
    bugs[[length(bugs) + 1L]] <- bug
  }
  
  message("TRIAGED bugs: ", n_triaged)
  message(
    "Additional candidate bugs with Triage Team reporter: ",
    n_team_reporter
  )
  message("Missing XML: ", n_missing_xml)
  
  fallback_ids <- index$bug_id[fallback]
  message("XML fallbacks (API or cache): ", sum(fallback))
  clean_bugzilla_cache(cache_dir, fallback_ids)
  
  bugs
}

parse_all_bugs <- function(bugs_dir) {
  paths <- list.files(bugs_dir, pattern = "\\.xml$", full.names = TRUE)
  
  bugs <- map(paths, function(path) {
    tryCatch(
      parse_bug(path),
      error = function(e) {
        warning("Could not parse ", basename(path), ": ", conditionMessage(e))
        NULL
      }
    )
  })
  
  compact(bugs)
}

dump_updated <- function(bugs) {
  changed <- vapply(bugs, `[[`, character(1), "changed")
  changed <- changed[nzchar(changed)]
  max(changed)
}

last_triager_comment_date <- function(bug) {
  comments <- bug$comments |>
    filter(.data$who %in% TEAM_LOGINS)
  
  if (nrow(comments) == 0) return(NA_character_)
  
  max(comments$date)
}

attachment_looks_like_patch <- function(row) {
  metadata <- paste(row$description, row$filename)
  
  if (str_detect(metadata, regex("\\b(patch|diff)\\b", ignore_case = TRUE))) {
    return(TRUE)
  }
  
  content <- row$content %||% ""
  
  str_detect(
    content,
    regex(
      "(^|\\n)(Index: |diff --git |@@ |--- .+\\n\\+\\+\\+ )",
      multiline = TRUE
    )
  )
}

team_patch_info <- function(bug) {
  attachments <- bug$attachments |> filter(attacher %in% TEAM_LOGINS)
  
  if (nrow(attachments) == 0) return(tibble())
  
  is_patch <- map_lgl(seq_len(nrow(attachments)), function(i) {
    attachment_looks_like_patch(attachments[i, , drop = FALSE])
  })
  
  attachments |>
    filter(is_patch) |>
    arrange(date)
}

bug_dossier <- function(bug) {
  comments <- bug$comments |>
    mutate(
      text = str_replace_all(text, "\r\n?", "\n"),
      entry = paste0(
        "COMMENT ", comment_count, " — ", who, " — ", date, "\n", text
      )
    )
  
  attachments <- bug$attachments |>
    mutate(
      entry = paste0(
        "ATTACHMENT ", attachment_id, " — ", attacher, " — ", date, "\n",
        description, " (", filename, ", ", type, ")\n",
        if_else(nzchar(content), content, "[attachment content unavailable]")
      )
    )
  
  paste(
    paste0("Bug ", bug$bug_id, ": ", bug$summary),
    paste0("Component: ", bug$component),
    paste0("Current status: ", bug$status),
    paste0("Reporter: ", bug$reporter),
    "",
    "COMMENTS",
    paste(comments$entry, collapse = "\n\n"),
    "",
    "ATTACHMENTS",
    if (nrow(attachments)) {
      paste(attachments$entry, collapse = "\n\n")
    } else {
      "[none]"
    },
    sep = "\n"
  )
}

hash_text <- function(x) {
  path <- tempfile()
  writeLines(x, path, useBytes = TRUE)
  on.exit(unlink(path), add = TRUE)
  unname(tools::md5sum(path))
}

gemini_classify <- function(dossier, prompt, api_key, model,
                            categories = TRIAGE_CATEGORIES) {
  schema <- list(
    type = "object",
    properties = list(
      category = list(type = "string", enum = categories),
      reason = list(
        type = "string",
        description = paste(
          "A concise reason for the classification.",
          "Use at most two sentences."
        )
      ),
      confidence = list(
        type = "string",
        enum = c("high", "medium", "low")
      )
    ),
    required = c("category", "reason", "confidence")
  )
  
  body <- list(
    contents = list(
      list(
        parts = list(
          list(text = paste(prompt, dossier, sep = "\n\n"))
        )
      )
    ),
    generationConfig = list(
      responseMimeType = "application/json",
      responseSchema = schema
    )
  )
  
  url <- paste0(
    "https://generativelanguage.googleapis.com/v1beta/models/",
    model,
    ":generateContent"
  )
  
  response <- request(url) |>
    req_headers("x-goog-api-key" = api_key) |>
    req_body_json(body, auto_unbox = TRUE) |>
    req_retry(max_tries = 3) |>
    req_error(is_error = function(resp) FALSE) |>
    req_perform()
  
  if (resp_status(response) >= 400) {
    stop(resp_body_string(response))
  }
  
  parsed <- resp_body_json(response, simplifyVector = FALSE)
  text <- parsed$candidates[[1]]$content$parts[[1]]$text
  result <- fromJSON(text, simplifyVector = TRUE)
  
  if (!result$category %in% categories) {
    stop("Unexpected AI category: ", result$category)
  }
  
  result
}

gemini_classify_with_retry <- function(
    dossier, prompt, api_key, model,
    categories = TRIAGE_CATEGORIES,
    max_attempts = 5
) {
  for (attempt in seq_len(max_attempts)) {
    result <- tryCatch(
      gemini_classify(
        dossier, prompt, api_key, model,
        categories = categories
      ),
      error = identity
    )
    
    if (!inherits(result, "error")) {
      return(result)
    }
    
    msg <- conditionMessage(result)
    
    is_429 <- grepl(
      "429|RESOURCE_EXHAUSTED|rate limit",
      msg,
      ignore.case = TRUE
    )
    
    is_503 <- grepl(
      "503|UNAVAILABLE",
      msg,
      ignore.case = TRUE
    )
    
    # Do not hide errors unrelated to temporary availability.
    if (!(is_429 || is_503)) {
      stop(msg, call. = FALSE)
    }
    
    # Give up retrying, but allow the report to be generated.
    if (attempt == max_attempts) {
      message(
        "Gemini unavailable after ", max_attempts,
        " attempts. Leaving patch unclassified."
      )
      
      return(list(
        category = "unclassified",
        reason = "Gemini classification unavailable after retries.",
        confidence = "low"
      ))
    }
    
    # Prefer the retry delay supplied by Gemini.
    retry_match <- regmatches(
      msg,
      regexec("retry in ([0-9.]+)s", msg, ignore.case = TRUE)
    )[[1]]
    
    if (length(retry_match) >= 2) {
      delay <- as.numeric(retry_match[2]) + 1
    } else if (is_503) {
      delay <- min(5 * 2^(attempt - 1), 60) +
        runif(1, 0, 1)
    } else {
      delay <- 30 * 2^(attempt - 1)
    }
    
    message(
      "Gemini ",
      if (is_503) "server unavailable" else "rate limit",
      ". Retrying in ",
      round(delay), " seconds (attempt ",
      attempt + 1, " of ", max_attempts, ")."
    )
    
    Sys.sleep(delay)
  }
}

read_cache <- function(path) {
  if (!file.exists(path) || file.info(path)$size == 0) {
    return(tibble(
      bug_id = integer(),
      input_hash = character(),
      category = character(),
      reason = character(),
      confidence = character(),
      model = character(),
      reviewed_at = character()
    ))
  }
  
  read_csv(path, show_col_types = FALSE)
}

classify_triaged <- function(bugs, cache_path, prompt_path) {
  api_key <- Sys.getenv("GEMINI_API_KEY")
  model <- Sys.getenv("GEMINI_MODEL", "gemini-3.5-flash-lite")
  
  if (!nzchar(api_key)) stop("GEMINI_API_KEY is not set.")
  
  prompt <- paste(readLines(prompt_path, warn = FALSE), collapse = "\n")
  cache <- read_cache(cache_path)
  output <- vector("list", length(bugs))
  
  for (i in seq_along(bugs)) {
    bug <- bugs[[i]]
    dossier <- bug_dossier(bug)
    input_hash <- hash_text(dossier)
    
    cached <- cache |>
      filter(bug_id == bug$bug_id, .data$input_hash == input_hash)
    
    if (nrow(cached) > 0) {
      result <- cached[1, ]
    } else {
      message("Classifying Bug ", bug$bug_id, " with ", model)
      ai <- gemini_classify(dossier, prompt, api_key, model)
      
      result <- tibble(
        bug_id = bug$bug_id,
        input_hash = input_hash,
        category = ai$category,
        reason = ai$reason,
        confidence = ai$confidence,
        model = model,
        reviewed_at = format(Sys.time(), tz = "UTC", usetz = TRUE)
      )
      
      cache <- bind_rows(
        cache |> filter(bug_id != bug$bug_id),
        result
      )
    }
    
    output[[i]] <- tibble(
      bug_id = bug$bug_id,
      summary = bug$summary,
      component = bug$component,
      reporter = bug$reporter,
      status = bug$status,
      last_triager_comment = last_triager_comment_date(bug),
      core_cc = core_cc_text(bug),
      category = result$category[[1]],
      reason = result$reason[[1]],
      confidence = result$confidence[[1]],
      reviewed_at = result$reviewed_at[[1]],
      model = result$model[[1]],
      bugzilla_url = paste0(BUGZILLA_URL, bug$bug_id)
    )
  }
  
  write_csv(cache |> arrange(bug_id), cache_path)
  bind_rows(output)
}

core_cc <- function(bug) {
  cc <- unique(as.character(bug$cc %||% character()))
  patches <- team_patch_info(bug)
  proposers <- if (nrow(patches)) {
    unique(patches$attacher)
  } else {
    character()
  }
  sort(setdiff(intersect(cc, CORE_LOGINS), proposers))
}

core_cc_text <- function(bug) {
  in_cc <- CORE_LOGINS %in% core_cc(bug)
  paste(sort(names(CORE_LOGINS)[in_cc]), collapse = ", ")
}

reviewed_by_core <- function(bug, patches) {
  if (nrow(patches) == 0) return(FALSE)
  
  latest <- patches |>
    arrange(desc(date)) |>
    slice(1)
  
  reviewers <- setdiff(CORE_LOGINS, latest$attacher)
  
  any(
    bug$comments$who %in% reviewers &
      bug$comments$date > latest$date
  )
}

report_patch_priority <- function(importance) {
  importance <- toupper(trimws(importance %||% "P5"))
  if (!nzchar(importance)) importance <- "P5"
  if (!importance %in% c(PATCH_PRIORITIES, "P5")) {
    warning("Unexpected Bugzilla importance: ", importance)
    return(NA_character_)
  }
  importance
}

latest_patch_dossier <- function(bug) {
  latest <- team_patch_info(bug) |>
    arrange(desc(date), desc(attachment_id)) |>
    slice(1)
  
  if (nrow(latest) == 0) {
    stop("No team patch for Bug ", bug$bug_id)
  }
  
  paste(
    "Classify ONLY this latest patch, not earlier proposals:",
    paste0(
      "Attachment ", latest$attachment_id, " by ", latest$attacher,
      " on ", latest$date, ": ", latest$description
    ),
    paste0("Filename: ", latest$filename),
    latest$content,
    "BACKGROUND DISCUSSION AND EARLIER PATCHES:",
    bug_dossier(bug),
    sep = "\n\n"
  )
}

classify_team_patches <- function(patches, bugs, cache_path, prompt_path) {
  if (nrow(patches) == 0) {
    patches$category <- character()
    patches$reason <- character()
    patches$confidence <- character()
    patches$reviewed_at <- character()
    patches$model <- character()
    return(patches)
  }
  
  api_key <- Sys.getenv("GEMINI_API_KEY")
  if (!nzchar(api_key)) stop("GEMINI_API_KEY is not set.")
  
  model <- Sys.getenv("GEMINI_MODEL", "gemini-3.5-flash-lite")
  prompt <- paste(readLines(prompt_path, warn = FALSE), collapse = "\n")
  cache <- read_cache(cache_path)
  
  output <- vector("list", nrow(patches))
  bug_ids <- vapply(bugs, `[[`, integer(1), "bug_id")
  
  cache_exists <- file.exists(cache_path) &&
    file.info(cache_path)$size > 0
  
  for (i in seq_len(nrow(patches))) {
    bug_id <- patches$bug_id[[i]]
    pos <- match(bug_id, bug_ids)
    
    if (is.na(pos)) stop("Missing bug data for Bug ", bug_id)
    
    bug <- bugs[[pos]]
    dossier <- latest_patch_dossier(bug)
    
    input_hash <- hash_text(
      paste(prompt, model, dossier, sep = "\n")
    )
    
    cached <- cache |>
      filter(
        .data$bug_id == .env$bug_id,
        .data$input_hash == .env$input_hash,
        .data$model == .env$model
      )
    
    if (nrow(cached) > 0) {
      result <- cached[nrow(cached), ]
    } else {
      message("Classifying latest patch for Bug ", bug_id)
      
      ai <- gemini_classify_with_retry(
        dossier, prompt, api_key, model,
        categories = PATCH_CATEGORIES
      )
      
      result <- tibble(
        bug_id = bug_id,
        input_hash = input_hash,
        category = ai$category,
        reason = ai$reason,
        confidence = ai$confidence,
        model = model,
        reviewed_at = format(
          Sys.time(), tz = "UTC", usetz = TRUE
        )
      )
      
      # Append immediately so successful classifications survive
      # a later failure in the report generation.
      if (result$category != "unclassified") {
        readr::write_csv(
          result,
          cache_path,
          append = cache_exists,
          col_names = !cache_exists
        )
        cache_exists <- TRUE
      }
      
      cache <- bind_rows(cache, result)
    }
    
    output[[i]] <- result |>
      select(category, reason, confidence, reviewed_at, model)
  }
  
  bind_cols(patches, bind_rows(output))
}

additional_team_patches <- function(bugs) {
  map_dfr(bugs, function(bug) {
    if (!bug$reporter %in% TEAM_LOGINS) return(tibble())
    if (bug$status == "TRIAGED") return(tibble())
    if (bug$status %in% c("CLOSED", "RESOLVED")) return(tibble())
    
    patches <- team_patch_info(bug)
    if (nrow(patches) == 0) return(tibble())
    if (reviewed_by_core(bug, patches)) return(tibble())
    
    tibble(
      bug_id = bug$bug_id,
      summary = bug$summary,
      component = bug$component,
      reporter = bug$reporter,
      status = bug$status,
      patch_date = max(patches$date),
      patch_count = nrow(patches),
      importance = bug$importance %||% "P5",
      priority = report_patch_priority(bug$importance),
      core_cc = core_cc_text(bug),
      bugzilla_url = paste0(BUGZILLA_URL, bug$bug_id)
    )
  })
}

format_bug_details <- function(date, cc = "") {
  date <- substr(date, 1, 10)
  cc[is.na(cc)] <- ""
  paste0(" (", date, ifelse(nzchar(cc), paste0(", in CC: ", cc), ""), ")")
}

markdown_bug <- function(id, summary, date, cc = "") {
  link <- paste0("[Bug ", id, "](", BUGZILLA_URL, id, ")")
  paste0("* ", link, " — ", summary, format_bug_details(date, cc))
}

patch_label <- function(category) {
  labels <- c(
    major = "major patch",
    minor = "minor patch",
    input_requested = "input requested",
    unclassified = "unclassified"
  )
  unname(labels[category])
}

format_patch_details <- function(date, category, cc = "") {
  date <- substr(date, 1, 10)
  cc[is.na(cc)] <- ""
  
  paste0(
    " (", patch_label(category), ", ", date,
    ifelse(nzchar(cc), paste0(", in CC: ", cc), ""),
    ")"
  )
}

markdown_patch <- function(id, summary, category, date, cc = "") {
  link <- paste0("[Bug ", id, "](", BUGZILLA_URL, id, ")")
  
  paste0(
    "* ", link, " — ", summary,
    format_patch_details(date, category, cc)
  )
}

plain_patch <- function(id, summary, category, date, cc = "") {
  paste0(
    "* Bug ", id, " — ", summary,
    format_patch_details(date, category, cc)
  )
}

previous_month_date <- function(date) {
  date <- as.Date(date)
  first_this_month <- as.Date(format(date, "%Y-%m-01"))
  last_previous_month <- first_this_month - 1
  first_previous_month <- as.Date(format(last_previous_month, "%Y-%m-01"))
  
  first_previous_month +
    min(
      as.integer(format(date, "%d")),
      as.integer(format(last_previous_month, "%d"))
    ) - 1L
}

next_month_name <- function(date) {
  first_next_month <- as.Date(format(as.Date(date), "%Y-%m-01")) + 32
  format(first_next_month, "%B")
}

read_report_date <- function(path = "README.md") {
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  
  pattern <- paste0(
    "^_Automatically generated from the R Bugzilla dump updated ",
    "([0-9]{4}-[0-9]{2}-[0-9]{2})\\._$"
  )
  
  matches <- regmatches(lines, regexec(pattern, lines))
  matches <- Filter(length, matches)
  
  if (length(matches) != 1) {
    stop("Could not uniquely find the report date in ", path, ".")
  }
  
  as.Date(matches[[1]][2])
}

git_file_at <- function(commit, path) {
  output <- suppressWarnings(system2(
    "git",
    c("show", paste0(commit, ":", path)),
    stdout = TRUE,
    stderr = FALSE
  ))
  
  status <- attr(output, "status")
  
  if ((!is.null(status) && status != 0) || length(output) == 0) {
    return(NULL)
  }
  
  read_csv(I(paste(output, collapse = "\n")), show_col_types = FALSE)
}

previous_report_snapshot <- function(report_date) {
  cutoff <- previous_month_date(report_date)
  before <- paste0(as.character(cutoff + 1), "T00:00:00Z")
  
  commit <- tryCatch(
    suppressWarnings(system2(
      "git",
      c("log", "-1", "--format=%H", paste0("--before=", before), "HEAD"),
      stdout = TRUE,
      stderr = FALSE
    )),
    error = function(e) character()
  )
  
  if (length(commit) == 0 || !nzchar(commit[[1]])) {
    return(NULL)
  }
  
  triaged <- git_file_at(commit[[1]], "data/triaged-bugs.csv")
  patches <- git_file_at(commit[[1]], "data/team-patches.csv")
  
  if (is.null(triaged) || is.null(patches)) {
    return(NULL)
  }
  
  list(
    triaged = triaged,
    patches = patches,
    since_date = cutoff
  )
}

report_change_summary <- function(triaged, patches, report_date) {
  previous <- previous_report_snapshot(report_date)
  
  if (is.null(previous)) {
    return(list(
      available = FALSE,
      since_date = previous_month_date(report_date)
    ))
  }
  
  current_triaged_ids <- unique(triaged$bug_id)
  previous_triaged_ids <- unique(previous$triaged$bug_id)
  
  current_patch_ids <- unique(patches$bug_id)
  previous_patch_ids <- unique(previous$patches$bug_id)
  
  list(
    available = TRUE,
    since_date = previous$since_date,
    
    triaged_added = length(setdiff(
      current_triaged_ids, previous_triaged_ids
    )),
    triaged_removed = length(setdiff(
      previous_triaged_ids, current_triaged_ids
    )),
    
    patches_added = length(setdiff(
      current_patch_ids, previous_patch_ids
    )),
    patches_removed = length(setdiff(
      previous_patch_ids, current_patch_ids
    ))
  )
}

write_change_summary <- function(summary, write, markdown = TRUE) {
  heading <- if (markdown) {
    "## Changes in past month"
  } else {
    "Changes in past month"
  }
  
  write(
    heading,
    if (markdown) "" else "----------------------"
  )
  
  if (!summary$available) {
    write("No previous report available for comparison.", "")
    return(invisible())
  }
  
  if (markdown) {
    write(
      "| | Added | Removed |",
      "|---|---:|---:|",
      paste0(
        "| Triaged bugs | ", summary$triaged_added,
        " | ", summary$triaged_removed, " |"
      ),
      paste0(
        "| Additional team patches | ", summary$patches_added,
        " | ", summary$patches_removed, " |"
      ),
      ""
    )
  } else {
    write(
      sprintf("%-25s %5s %7s", "", "Added", "Removed"),
      sprintf(
        "%-25s %5d %7d",
        "Triaged bugs",
        summary$triaged_added,
        summary$triaged_removed
      ),
      sprintf(
        "%-25s %5d %7d",
        "Additional team patches",
        summary$patches_added,
        summary$patches_removed
      ),
      ""
    )
  }
}

write_readme <- function(triaged, patches, dump_date, path = "README.md") {
  changes <- report_change_summary(triaged, patches, dump_date)
  
  con <- file(path, open = "wt", encoding = "UTF-8")
  on.exit(close(con))
  
  write <- function(...) writeLines(c(...), con, useBytes = TRUE)
  
  write(
    "# Current TRIAGED bugs and patches from Triage Team",
    "",
    paste0(
      "_Automatically generated from the R Bugzilla dump updated ",
      format(as.Date(dump_date), "%Y-%m-%d"),
      "._"
    ),
    ""
  )
  
  write_change_summary(changes, write)
  
  write(
    "## Triaged bugs",
    "",
    "_Dates show the most recent triager comment on the bug._",
    "_Core developers in CC should not be assumed responsible for action._",
    ""
  )
  
  for (category in TRIAGE_CATEGORIES) {
    x <- triaged |>
      filter(.data$category == .env$category) |>
      arrange(last_triager_comment, bug_id)
    
    write(paste0("### ", category), "")
    
    if (nrow(x) == 0) {
      write("_None._", "")
      next
    }
    
    lines <- markdown_bug(x$bug_id, x$summary, x$last_triager_comment,
                         x$core_cc)
    write(lines, "")
  }
  
  write(
    "## Additional Triage Team patches awaiting review",
    "",
    "_Dates show when the patch was submitted._",
    "_Core developers in CC should not be assumed responsible for action._",
    ""
  )
  
  for (priority in PATCH_PRIORITIES) {
    group <- patches |> filter(.data$priority == .env$priority)
    write(paste0("### ", priority), "",
          PATCH_PRIORITY_DESCRIPTIONS[[priority]], "")
    if (nrow(group) == 0) {
      write("_None._", "")
      next
    }
    for (component in sort(unique(group$component))) {
      x <- group |>
        filter(.data$component == .env$component) |>
        arrange(patch_date, bug_id)
      write(paste0("#### ", component), "",
            markdown_patch(
              x$bug_id, x$summary, x$category, x$patch_date, x$core_cc
            ),
            "")
    }
  }

  write(
    "## About this report",
    "",
    paste(
      "This report is generated automatically from R Bugzilla data.",
      "Classifications of TRIAGED bugs and additional team patches",
      "are generated with assistance from generative AI and are intended",
      "to support, rather than replace, human review.",
      "Priorities for additional patches are based on Bugzilla",
      "Importance, assigned by triagers."
    ),
    "",
    paste(
      "The code for this project has been developed with substantial",
      "assistance from generative AI. The maintainers review and test",
      "generated code before it is incorporated into the repository."
    ),
    ""
  )
}

plain_bug <- function(id, summary, date, cc = "") {
  paste0("* Bug ", id, " — ", summary, format_bug_details(date, cc))
}

write_plain_text_report <- function(
    triaged,
    patches,
    readme_url,
    report_date,
    path = "monthly-email.txt"
) {
  changes <- report_change_summary(triaged, patches, report_date)
  
  con <- file(path, open = "wt", encoding = "UTF-8")
  on.exit(close(con))
  
  write <- function(...) writeLines(c(...), con, useBytes = TRUE)
  
  write(
    "Current TRIAGED bugs and patches from Triage Team",
    "=================================================",
    ""
  )
  
  write_change_summary(changes, write, markdown = FALSE)
  
  write(
    "Triaged bugs",
    "-------------",
    "",
    "Dates show the most recent triager comment on the bug.",
    ""
  )
  
  for (category in TRIAGE_CATEGORIES) {
    x <- triaged |>
      filter(.data$category == .env$category) |>
      arrange(last_triager_comment, bug_id)
    
    if (nrow(x) == 0) next
    
    write(
      paste0(category, " (", nrow(x), ")"),
      "",
      plain_bug(x$bug_id, x$summary, x$last_triager_comment,
                x$core_cc),
      ""
    )
  }
  
  write(
    "Additional Triage Team patches awaiting review",
    "-----------------------------------------------",
    "",
    "Dates show when the patch was submitted.",
    ""
  )
  
  for (priority in PATCH_PRIORITIES) {
    group <- patches |> filter(.data$priority == .env$priority)
    write(paste0(priority, " (", nrow(group), ")"),
          PATCH_PRIORITY_DESCRIPTIONS[[priority]], "")
    if (nrow(group) == 0) {
      write("None.", "")
      next
    }
    for (component in sort(unique(group$component))) {
      x <- group |>
        filter(.data$component == .env$component) |>
        arrange(patch_date, bug_id)
      write(paste0("  ", component, " (", nrow(x), ")"), "",
            paste0("  ", 
                   plain_patch(
                     x$bug_id, x$summary, x$category, x$patch_date, x$core_cc
                   )),
            "")
    }
  }

  write("Full current report (updated daily):", readme_url, "")
}
