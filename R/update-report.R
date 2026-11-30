# for local update/testing
# download.file(Sys.getenv("BUG_STATS_URL"), "bug-stats.tar.gz", mode = "wb")
# untar("bug-stats.tar.gz", exdir = "bug-stats")
source("R/common.R")

args <- commandArgs(trailingOnly = TRUE)
data_root <- if (length(args) > 0) args[[1]] else "bug-stats"

bugs_dir <- find_data_dir(data_root, "bugs")
contribs_dir <- find_data_dir(data_root, "contribs")

index <- read_contribs(contribs_dir)
dump_date <- max(index$changeddate)

current_index <- index |>
  filter(
    bug_status == "TRIAGED" |
      (!bug_status %in% c("CLOSED", "RESOLVED") & resolution == "")
  )

bugs <- build_current_bugs(current_index, bugs_dir)

message(
  "Loaded ", length(bugs), " current bugs from ",
  nrow(index), " bugs in contributor data."
)

triaged_bugs <- keep(bugs, ~ identical(.x$status, "TRIAGED"))

message("Current TRIAGED bugs: ", length(triaged_bugs))

dir.create("data", showWarnings = FALSE, recursive = TRUE)

triaged <- classify_triaged(
  triaged_bugs,
  cache_path = "data/ai-cache.csv",
  prompt_path = "prompts/classify-triaged-bug.md"
) |>
  arrange(
    factor(category, levels = TRIAGE_CATEGORIES), 
    last_triager_comment, 
    bug_id
  )

patches <- additional_team_patches(bugs)

patches <- classify_team_patches(
  patches, bugs,
  cache_path = "data/patch-ai-cache.csv",
  prompt_path = "prompts/classify-team-patch.md"
) |>
  arrange(
    factor(priority, levels = PATCH_PRIORITIES),
    component, patch_date, bug_id
  )

write_csv(triaged, "data/triaged-bugs.csv")
write_csv(patches, "data/team-patches.csv")

write_readme(triaged, patches, dump_date)
