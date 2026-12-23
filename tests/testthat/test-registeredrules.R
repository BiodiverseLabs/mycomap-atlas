# A pull by the pull rules paper E3's entry registered (pull-occurrences
# --rules=e3-registered, R/occurrences.R), and the read-out that accepts no
# other (atlas_e3_check_pull, R/studye3.R).

rules_tsv <- function(df) {
  df[] <- lapply(df, function(x) ifelse(is.na(x), "", as.character(x)))
  paste(c(paste(names(df), collapse = "\t"), do.call(paste, c(df, sep = "\t"))), collapse = "\n")
}

# Five records: two of a fungus, one under a section's name, one under a name
# on the list of names that are no species, one of a plant.
rules_records <- function() {
  one <- fake_occurrences()
  out <- rbind(one, one)[1:5, ]
  out$id <- as.character(1:5)
  out$observation_id <- letters[1:5]
  out$scientific_name <- c("Amanita muscaria", "Amanita muscaria", "Cortinarius sect. Calochroi", "Billie Jean",
                           "Quercus alba")
  rownames(out) <- NULL
  out
}

# A pull through a stand-in for the SQL route: what it asked, and its manifest.
# GBIF knows the plant; the hidden-place, unvalidated and waterfall queries
# answer as an empty .org would.
rules_pull <- function(..., records = rules_records(), log_fails = FALSE, drop_list = TRUE, unsure = character()) {
  asked <- character()
  kingdoms_asked <- 0L
  if (isTRUE(drop_list)) {
    dir.create(atlas_path("occurrences"), recursive = TRUE, showWarnings = FALSE)
    utils::write.table(data.frame(by = "id", id = "999", reason = "r", added_at = "2026-10-13T06:15:00Z"),
                       atlas_exclude_path(), sep = "\t", quote = FALSE, row.names = FALSE)
  }
  testthat::local_mocked_bindings(
    atlas_pull_kingdoms = function(names) {
      kingdoms_asked <<- kingdoms_asked + 1L
      structure(stats::setNames(ifelse(unique(names) %in% c("Quercus alba", unsure), "Plantae", "Fungi"), unique(names)),
                exact = "Quercus alba")
    },
    atlas_run_sql = function(sql, host = NULL) {
      asked <<- c(asked, sql)
      if (startsWith(sql, "SELECT g.observation_id")) return("observation_id\tsource\tslot\tvalidation_date")
      if (startsWith(sql, "SELECT o.id, s.species_name")) {
        return(rules_tsv(data.frame(id = records$id, species_name = records$scientific_name)))
      }
      if (grepl("FROM name_change_log", sql, fixed = TRUE)) {
        if (log_fails) stop("the log did not answer")
        if (!grepl("l.id > 0 ", sql, fixed = TRUE)) return("")
        row <- as.list(stats::setNames(rep("", length(ATLAS_NAME_CHANGE_COLUMNS)), ATLAS_NAME_CHANGE_COLUMNS))
        row[c("id", "logged_at", "old_name", "new_name", "kind", "respelling")] <-
          list("7", "2026-10-25 12:00:00", "A a", "B b", "rename", "f")
        return(rules_tsv(as.data.frame(row, stringsAsFactors = FALSE)))
      }
      if (grepl("o.id > 0 ", sql, fixed = TRUE) && grepl("ORDER BY o.id LIMIT", sql, fixed = TRUE)) return(rules_tsv(records))
      ""
    }
  )
  manifest <- suppressWarnings(atlas_pull_occurrences(host = "test", quiet = TRUE, ...))
  list(manifest = manifest, asked = asked, kingdoms_asked = kingdoms_asked)
}
rules_name <- ATLAS_E3_PULL_RULES$name

test_that("a pull by E3's registered rules keeps the 1 km cutoff, every two-word name and every kingdom; the ordinary pull does not", {
  with_data_dir({
    run <- rules_pull(rules = rules_name)
    expect_setequal(atlas_read_occurrences()$scientific_name, unique(rules_records()$scientific_name))
    expect_equal(run$manifest$records, 5L)
    expect_match(run$asked[[1]], "positional_accuracy > 1000)", fixed = TRUE)
    expect_false(any(grepl("positional_accuracy > 2000", run$asked, fixed = TRUE)))
    expect_equal(run$manifest$max_accuracy_m, 1000)
    expect_match(run$manifest$sql, "positional_accuracy > 1000)", fixed = TRUE)
    expect_equal(run$manifest$rules, ATLAS_E3_PULL_RULES)
    expect_equal(run$manifest$kingdom_left_out$records, 0L)
    audit <- jsonlite::fromJSON(atlas_label_audit_path(), simplifyVector = FALSE)
    expect_equal(audit$modelled, 5L)
    expect_equal(audit$not_species$records, 0L)
  })
  with_data_dir({
    run <- rules_pull()
    expect_identical(unique(atlas_read_occurrences()$scientific_name), "Amanita muscaria")
    expect_match(run$asked[[1]], "positional_accuracy > 2000)", fixed = TRUE)
  })
})

test_that("a record whose joined name is another kingdom's leaves the ordinary pull for good, and stays in a pull by E3's registered rules", {
  # .org files an earlier name of a fungus under a name GBIF holds as a plant.
  records <- rules_records()
  records$scientific_name[[2]] <- "Amanita prior"
  joined <- list(list(earlierName = "Amanita prior", writings = list("Amanita prior"), currentNames = list("Quercus alba"),
                      sources = list("mycomap"), kind = NULL, changedAt = NULL))
  lists_read <- 0L
  local_mocked_bindings(atlas_pull_synonymy = function(...) {
    lists_read <<- lists_read + 1L
    list(snapshot = list(names = joined), info = list(status = "held", sha256 = strrep("a", 64)))
  })
  with_data_dir({
    run <- rules_pull(records = records)
    expect_equal(lists_read, 1L)
    # It left with the plant's own record, and the count of joins, made of the
    # records kept, does not show it.
    expect_equal(run$manifest$kingdom_left_out$records, 2L)
    expect_equal(run$manifest$synonymy$folded_records, 0L)
    read <- atlas_read_occurrences()
    expect_false("2" %in% read$id)
    # Reading it without its joins cannot bring the record back.
    expect_false("2" %in% atlas_e3_unfold(read)$pull$id)
  })
  lists_read <- 0L
  with_data_dir({
    run <- rules_pull(rules = rules_name, records = records)
    expect_equal(lists_read, 0L)
    read <- atlas_read_occurrences()
    expect_identical(read$scientific_name[read$id == "2"], "Amanita prior")
    expect_false(ATLAS_E3_JOIN_FIELD %in% names(read))
    expect_equal(run$manifest$synonymy$folded_records, 0L)
    expect_equal(atlas_e3_unfold(read)$records, 0L)
  })
})

test_that("a name the ordinary pull sets aside as maybe a plant stays in a pull by E3's registered rules", {
  records <- rules_records()
  records$scientific_name[[2]] <- "Amanita sp. 'IN01'"
  with_data_dir({
    run <- rules_pull(records = records, unsure = "Amanita sp. 'IN01'")
    expect_false("2" %in% atlas_read_occurrences()$id)
    expect_equal(run$manifest$kingdom_set_aside$records, 1L)
  })
  with_data_dir({
    run <- rules_pull(rules = rules_name, records = records, unsure = "Amanita sp. 'IN01'")
    read <- atlas_read_occurrences()
    expect_identical(read$scientific_name[read$id == "2"], "Amanita sp. 'IN01'")
    expect_equal(run$kingdoms_asked, 0L)
    expect_equal(run$manifest$kingdom_set_aside$records, 0L)
  })
})

test_that("a pull by E3's registered rules asks .org only for the records, their names and dates, and the name-change log", {
  with_data_dir({
    run <- rules_pull(rules = rules_name)
    expect_equal(run$kingdoms_asked, 0L)
    for (other in c("unvalidated_counts", "AS privacy", "inat_coarse", "max(id)")) {
      expect_false(any(grepl(other, run$asked, fixed = TRUE)), info = other)
    }
    expect_true(any(grepl("FROM name_change_log", run$asked, fixed = TRUE)))
    expect_false(file.exists(atlas_qa_path()))
    expect_false(file.exists(atlas_privacy_path()))
  })
})

test_that("an ordinary pull is what it was: its own rules, its own query, and no word of any others", {
  expect_identical(atlas_occurrence_sql(5, 10), atlas_occurrence_sql(5, 10, max_m = ATLAS_MAX_ACCURACY_M))
  with_data_dir({
    run <- rules_pull()
    expect_false("rules" %in% names(run$manifest))
    expect_false(grepl("e3-registered", paste(readLines(atlas_path("occurrences", "latest.json")), collapse = ""), fixed = TRUE))
    expect_equal(run$manifest$max_accuracy_m, ATLAS_MAX_ACCURACY_M)
    expect_equal(run$kingdoms_asked, 1L)
    # The counts, the waterfall, and the hidden-place list's first question.
    for (own in c("unvalidated_counts", "inat_coarse", "max(id)")) {
      expect_true(any(grepl(own, run$asked, fixed = TRUE)), info = own)
    }
    expect_true(file.exists(atlas_qa_path()))
  })
})

test_that("a pull by E3's registered rules is refused in a directory that holds anything else, before .org is asked", {
  refused <- function(setup, why) with_data_dir({
    setup()
    local_mocked_bindings(atlas_run_sql = function(...) stop("asked .org"))
    expect_error(atlas_pull_occurrences(host = "test", quiet = TRUE, rules = rules_name), why)
    expect_false(dir.exists(atlas_path("raw")))
  })
  with_list <- function() {
    dir.create(atlas_path("occurrences"), recursive = TRUE)
    writeLines("by\tid\treason\tadded_at", atlas_exclude_path())
  }
  for (held in c("models", "releases", "public", "locks")) {
    refused(function() { with_list(); dir.create(atlas_path(held)) }, paste0("directory of its own.*also holds ", held))
  }
  refused(function() { with_list(); atlas_write_json(list(stamp = "x"), atlas_path("occurrences", "latest.json")) },
          "made by other rules")
  refused(function() NULL, "needs the drop list")
  # Its own earlier pull is no reason to refuse.
  with_data_dir({
    rules_pull(rules = rules_name)
    expect_equal(rules_pull(rules = rules_name)$manifest$records, 5L)
  })
})

test_that("only the registered rules have a name, and they make full pulls only", {
  expect_null(atlas_pull_rules(NULL))
  expect_error(atlas_pull_occurrences(rules = "mine", dry_run = TRUE), "unknown pull rules: mine")
  expect_error(atlas_pull_occurrences(rules = TRUE, dry_run = TRUE), "unknown pull rules")
  expect_error(atlas_pull_occurrences(rules = rules_name, since = "2026-12-01"), "a full pull")
  expect_error(atlas_pull_occurrences(rules = rules_name, max_rows = 5), "a full pull")
  shown <- capture.output(atlas_pull_occurrences(rules = rules_name, dry_run = TRUE))
  expect_length(shown, 1L)
  expect_match(shown, "positional_accuracy > 1000)", fixed = TRUE)
  got <- NULL
  local_mocked_bindings(atlas_pull_occurrences = function(...) got <<- list(...))
  atlas_main(c("pull-occurrences", "--rules=e3-registered"))
  expect_identical(got$rules, "e3-registered")
  atlas_main("pull-occurrences")
  expect_null(got$rules)
})

test_that("a read-out takes a staged pull made by the registered rules, and refuses any other", {
  store <- fresh_store()
  with_data_dir({
    rules_pull(rules = rules_name)
    atlas_stage_pull(store, "private/study/e3-pull/")
  })
  fresh <- atlas_e3_fresh(store, "private/study/e3-pull/")
  expect_true(atlas_e3_check_pull(fresh))
  ordinary <- fresh
  ordinary$manifest$rules <- NULL
  expect_error(atlas_e3_check_pull(ordinary), "not made by the rules E3 registered")
  wider <- fresh
  wider$manifest$rules$max_accuracy_m <- 2000
  expect_error(atlas_e3_check_pull(wider), "not made by the rules E3 registered")
  # The read-out itself stops there, for scores and for counts alike.
  local_mocked_bindings(atlas_e3_check_cache = function(...) list(), atlas_score_model_maps = function(...) stop("scored"))
  view <- list(manifest = list(purpose = NULL), pulled_at = "2026-10-12T05:10:17Z")
  for (counts in c(TRUE, FALSE)) {
    expect_error(atlas_e3_study(store = NULL, release = "r1", from = "2026-10-14", until = "2026-12-15", view = view,
                                release_pull = data.frame(), fresh = ordinary, counts_only = counts, quiet = TRUE),
                 "not made by the rules E3 registered")
  }
})

test_that("a read-out refuses a pull whose name-change log is missing or was not read to its end", {
  store <- fresh_store()
  with_data_dir({
    rules_pull(rules = rules_name, log_fails = TRUE)
    atlas_stage_pull(store, "private/study/e3-failed/")
  })
  expect_error(atlas_e3_check_pull(atlas_e3_fresh(store, "private/study/e3-failed/")), "name-change log is missing")
  with_data_dir({
    rules_pull(rules = rules_name)
    cut <- atlas_e3_fresh(NULL)
    expect_true(atlas_e3_check_pull(cut))
    cut$changes$last_error <- "page 2 did not answer"
    expect_error(atlas_e3_check_pull(cut), "not read to its end")
    unlink(atlas_name_changes_path())
    atlas_stage_pull(store, "private/study/e3-none/")
  })
  expect_error(atlas_e3_check_pull(atlas_e3_fresh(store, "private/study/e3-none/")), "name-change log is missing")
})
