# MycoMap synonymy: records under an earlier name are modelled under the name
# .org files them under now (R/synonymy.R).

synonymy_records <- function(names) {
  data.frame(id = as.character(seq_along(names)), scientific_name = names, latitude = "45",
             longitude = "-100", observed_on = "2025-01-01", stringsAsFactors = FALSE)
}

folds_by <- function(entries = synonymy_fixture()) atlas_synonymy_map(entries)

test_that("an earlier name is folded only when all its current names are one taxon", {
  built <- folds_by()
  use <- stats::setNames(built$entries$use, built$entries$earlier)
  expect_true(use[["Amanita \"multisquamosa-01\""]])
  expect_true(use[["Perenniporia ohiensis"]])
  # Splits stay: two taxa, and two writings Atlas's key keeps apart.
  expect_false(use[["Inocybe \"sp-IN23\""]])
  expect_false(use[["Phaeocollybia \"sp-NY01\""]])
  expect_false(atlas_name_key("Inocybe \"sp-IN23\"") %in% built$map$key)
  expect_false(atlas_name_key("Phaeocollybia \"sp-NY01\"") %in% built$map$key)
  occurrences <- atlas_apply_synonymy(synonymy_records(c("Inocybe \"sp-IN23\"", "Phaeocollybia \"sp-NY01\"")),
                                      built$map)
  expect_equal(occurrences$scientific_name, c("Inocybe \"sp-IN23\"", "Phaeocollybia \"sp-NY01\""))
  expect_true(all(is.na(occurrences$synonymy_name)))
  # Current names that are one taxon in two spellings fold, onto the first.
  same <- list(list(earlierName = "Russula \"sp-IN01\"", currentNames = list("Russula sp. 'brevipes'",
                                                                             "Russula \"sp-brevipes\"")))
  expect_equal(atlas_synonymy_map(same)$map$current, "Russula sp. 'brevipes'")
})

test_that("nothing is folded onto, or from, a name that is not species level", {
  built <- folds_by()
  row <- built$entries[built$entries$earlier == "Mycena sp. 'PNW99'", ]
  expect_false(row$use)
  expect_match(row$reason, "current name is not a name Atlas models")
  above <- list(list(earlierName = "Amanita sect. Caesarae", currentNames = list("Amanita caesarea")),
                list(earlierName = "Cortinarius harrower135", currentNames = list("Fungi")))
  expect_equal(atlas_synonymy_map(above)$entries$use, c(FALSE, FALSE))
  occurrences <- atlas_apply_synonymy(synonymy_records("Mycena sp. 'PNW99'"), built$map)
  expect_equal(occurrences$scientific_name, "Mycena sp. 'PNW99'")
})

test_that("a record is matched against every writing of the earlier name", {
  # Atlas's own key keeps these two apart; the list's writings join them.
  expect_false(identical(atlas_name_key("Amanita \"multisquamosa-01\""),
                         atlas_name_key("Amanita sp. 'multisquamosa-01'")))
  occurrences <- atlas_apply_synonymy(
    synonymy_records(c("Amanita \"multisquamosa-01\"", "Amanita sp. 'multisquamosa-01'", "Amanita sp. 'subvelatipes'")),
    folds_by()$map
  )
  expect_equal(unique(occurrences$scientific_name), "Amanita sp. 'subvelatipes'")
  expect_equal(occurrences$original_name,
               c("Amanita \"multisquamosa-01\"", "Amanita sp. 'multisquamosa-01'", "Amanita sp. 'subvelatipes'"))
  # Absent writings mean the earlier name alone.
  bare <- list(list(earlierName = "Perenniporia ohiensis", currentNames = list("Truncospora ohiensis")))
  expect_equal(atlas_synonymy_map(bare)$map$key, atlas_name_key("Perenniporia ohiensis"))
})

test_that("a folded record takes the spelling the pull's own records of that taxon use, and folding twice changes nothing", {
  records <- synonymy_records(c(rep("Perenniporia ohiensis", 5), rep("Truncospora \"ohiensis\"", 2), "Truncospora ohiensis"))
  entries <- list(list(earlierName = "Perenniporia ohiensis", currentNames = list("Truncospora ohiensis")))
  # Spellings Atlas joins anyway: give the current name the pull's majority spelling.
  records$scientific_name[6:8] <- c("Truncospora sp. 'X1'", "Truncospora sp. 'X1'", "Truncospora \"sp-X1\"")
  entries[[1]]$currentNames <- list("Truncospora \"sp-X1\"")
  map <- atlas_synonymy_map(entries)$map
  once <- atlas_apply_synonymy(records, map)
  expect_equal(unique(once$scientific_name), "Truncospora sp. 'X1'")
  expect_equal(once$original_name, records$scientific_name)
  expect_equal(once$synonymy_name[1:5], rep("Truncospora sp. 'X1'", 5))
  expect_equal(atlas_apply_synonymy(once, map), once)
  expect_equal(atlas_canonicalise_occurrences(once), once)
  # With no record under it, the current name is written as .org writes it.
  alone <- atlas_apply_synonymy(synonymy_records("Perenniporia ohiensis"), folds_by()$map)
  expect_equal(alone$scientific_name, "Truncospora ohiensis")
  # An empty map folds nothing, and says so in the column.
  none <- atlas_apply_synonymy(records, NULL)
  expect_true(all(is.na(none$synonymy_name)))
  expect_equal(none$scientific_name, atlas_canonicalise_occurrences(records)$scientific_name)
})

test_that("a current name that is itself an earlier name, or a writing filed under two taxa, is left alone", {
  chain <- list(list(earlierName = "Mycena sp. 'PNW10'", currentNames = list("Mycena subcana")),
                list(earlierName = "Mycena subcana", currentNames = list("Mycena sp. 'PNW10'")))
  built <- atlas_synonymy_map(chain)
  expect_equal(built$entries$use, c(FALSE, FALSE))
  expect_equal(nrow(built$map), 0L)
  torn <- list(list(earlierName = "Cortinarius harrower135", currentNames = list("Cortinarius hirtus")),
               list(earlierName = "Cortinarius \"harrower135\"", writings = list("Cortinarius harrower135"),
                    currentNames = list("Cortinarius flexipes")),
               list(earlierName = "Perenniporia ohiensis", currentNames = list("Truncospora ohiensis")))
  built <- atlas_synonymy_map(torn)
  expect_equal(built$entries$use, c(FALSE, FALSE, TRUE))
  expect_match(built$entries$reason[[1]], "two current names")
})

test_that("a spelling of its own current name is no fold: Atlas joins spellings anyway", {
  spelling <- list(list(earlierName = "Tricholoma sp-IN13", currentNames = list("Tricholoma sp. 'IN13'")))
  built <- atlas_synonymy_map(spelling)
  expect_false(built$entries$use)
  expect_equal(nrow(built$map), 0L)
})

# ---- reading the list ---------------------------------------------------------

serve <- function(body, status = 200L, seen = new.env()) {
  seen$calls <- 0L
  function(url) {
    seen$calls <- seen$calls + 1L
    seen$url <- url
    if (inherits(body, "error")) stop(body)
    list(status = status, body = body)
  }
}

test_that("the list read is kept beside the pull with its sha256, and an unchanged list keeps the held file", {
  with_data_dir({
    out <- atlas_pull_synonymy(fetch = serve(synonymy_answer()), url = "https://example.test/s", quiet = TRUE)
    expect_equal(out$info$status, "fetched")
    expect_equal(out$info$sha256, atlas_sha256(atlas_synonymy_path()))
    expect_equal(out$info$names, 5L)
    expect_equal(out$info$generated_at, "2026-12-10T12:00:00.000Z")
    expect_false(is.na(out$info$fetched_at))
    expect_equal(out$snapshot$names[[1]]$writings, c("Amanita \"multisquamosa-01\"", "Amanita sp. 'multisquamosa-01'"))
    first <- out$info
    again <- atlas_pull_synonymy(fetch = serve(synonymy_answer(generated = "2026-12-11T00:00:00.000Z")),
                                 url = "https://example.test/s", now = Sys.time() + 86400, quiet = TRUE)
    expect_equal(again$info$status, "unchanged")
    expect_equal(again$info$sha256, first$sha256)
    expect_equal(again$info$fetched_at, first$fetched_at)
  })
})

test_that("a failed read, an answer that is not the list, or a much shorter one keeps the held list", {
  with_data_dir({
    held <- atlas_pull_synonymy(fetch = serve(synonymy_answer()), url = "u", quiet = TRUE)$info
    attempts <- list(
      error = serve(simpleError("Timeout was reached")),
      status = serve("Not Found", status = 404L),
      # A list with an error status is not taken either.
      status_list = serve(synonymy_answer(synonymy_fixture()[1:4]), status = 503L),
      text = serve("<html>Cloudflare</html>"),
      shape = serve("{\"rows\": []}"),
      empty = serve(synonymy_answer(list())),
      short = serve(synonymy_answer(synonymy_fixture()[1:2]))
    )
    for (what in names(attempts)) {
      out <- atlas_pull_synonymy(fetch = attempts[[what]], url = "u", quiet = TRUE)
      expect_equal(out$info$status, "held", info = what)
      expect_equal(out$info$sha256, held$sha256, info = what)
      expect_equal(length(out$snapshot$names), 5L, info = what)
      expect_true(nzchar(out$info$why), info = what)
    }
    # Half the held list is still the list.
    out <- atlas_pull_synonymy(fetch = serve(synonymy_answer(synonymy_fixture()[c(1, 2, 5)])), url = "u", quiet = TRUE)
    expect_equal(out$info$status, "fetched")
  })
})

test_that("with no list held and none read, nothing is folded and the pull says so", {
  with_data_dir({
    seen <- new.env()
    out <- atlas_pull_synonymy(fetch = serve(simpleError("Could not resolve host")), url = "u", quiet = TRUE)
    expect_equal(out$info$status, "none")
    expect_null(out$snapshot)
    expect_true(is.na(out$info$sha256))
    expect_equal(nrow(atlas_synonymy_map(out$snapshot$names)$map), 0L)
    # Off reads nothing at all.
    fetch <- serve(synonymy_answer(), seen = seen)
    off <- atlas_pull_synonymy(fetch = fetch, url = "off", quiet = TRUE)
    expect_equal(seen$calls, 0L)
    expect_equal(off$info$status, "none")
  })
})

test_that("the request names Atlas and has a timeout", {
  skip_if_not_installed("curl")
  seen <- new.env()
  testthat::local_mocked_bindings(
    curl_fetch_memory = function(url, handle) {
      seen$url <- url
      list(status_code = 200L, content = charToRaw(synonymy_answer()))
    },
    .package = "curl"
  )
  out <- atlas_synonymy_http("https://example.test/s")
  expect_equal(out$status, 200L)
  expect_equal(seen$url, "https://example.test/s")
  expect_equal(ATLAS_SYNONYMY_USER_AGENT, "MycoMap Atlas pull (mycomap.org)")
})

# ---- reading a pull ------------------------------------------------------------

test_that("a pull is never re-folded when it is read, and a folded pull reads as it was made", {
  with_data_dir({
    atlas_pull_synonymy(fetch = serve(synonymy_answer()), url = "u", quiet = TRUE)
    # A pull made before folds: its records stay under the earlier name.
    old <- synonymy_records(c("Perenniporia ohiensis", "Perenniporia ohiensis", "Truncospora ohiensis"))
    atlas_write_tsv_gz(old, atlas_path("occurrences", "occurrences-old.tsv.gz"))
    atlas_write_json(list(file = "occurrences-old.tsv.gz"), atlas_path("occurrences", "latest.json"))
    read <- atlas_read_occurrences()
    expect_equal(read$scientific_name, old$scientific_name)
    # A folded pull keeps its folds when read, though its original_name is the earlier name.
    folded <- atlas_apply_synonymy(old, folds_by()$map)
    atlas_write_tsv_gz(folded, atlas_path("occurrences", "occurrences-new.tsv.gz"))
    atlas_write_json(list(file = "occurrences-new.tsv.gz"), atlas_path("occurrences", "latest.json"))
    read <- atlas_read_occurrences()
    expect_equal(read$scientific_name, rep("Truncospora ohiensis", 3))
    expect_equal(read$original_name, old$scientific_name)
    expect_equal(atlas_fingerprint(read), atlas_fingerprint(folded))
  })
})

test_that("a fold is reported apart from spelling merges, with the list's sha256", {
  occurrences <- atlas_apply_synonymy(
    synonymy_records(c("Amanita \"multisquamosa-01\"", "Amanita sp. 'multisquamosa-01'", "Amanita sp. 'subvelatipes'",
                       "Mycena sp. 'IN10'", "Mycena \"sp-IN10\"", "Mycena sp. 'IN10'")),
    folds_by()$map
  )
  merges <- atlas_synonym_merges(occurrences, "abc123")
  expect_equal(merges$earlier, c("Amanita \"multisquamosa-01\"", "Amanita sp. 'multisquamosa-01'"))
  expect_equal(merges$current, rep("Amanita sp. 'subvelatipes'", 2))
  expect_equal(merges$records, c(1L, 1L))
  expect_equal(merges$snapshot_sha256, rep("abc123", 2))
  spelling <- atlas_name_merges(occurrences)
  expect_equal(spelling$spelling, "Mycena \"sp-IN10\"")
})

# ---- a pull ---------------------------------------------------------------------

pull_records <- function() {
  records <- synthetic_occurrences(c("Amanita sp. 'subvelatipes'" = 6, "Perenniporia ohiensis" = 5,
                                     "Amanita \"multisquamosa-01\"" = 4, "Inocybe \"sp-IN23\"" = 3))
  records$id <- as.character(seq_len(nrow(records)))
  records$observation_id <- records$id
  records
}

pull_with_synonymy <- function(records, fetch, url = "https://example.test/synonymy", since = NULL) {
  testthat::local_mocked_bindings(
    atlas_run_sql = function(sql, host) {
      if (startsWith(sql, "SELECT l.id") || startsWith(sql, "SELECT r.id")) return("")
      if (startsWith(sql, "SELECT g.observation_id")) return(first_green_none)
      if (startsWith(sql, "SELECT o.id, s.species_name")) {
        return(synonymy_tsv(data.frame(id = records$id, species_name = records$scientific_name)))
      }
      if (grepl("not_yet_validated", sql, fixed = TRUE)) return("taxon\tnot_yet_validated\twith_coordinates")
      synonymy_tsv(records)
    },
    atlas_synonymy_http = fetch
  )
  with_env(c(ATLAS_SYNONYMY_URL = url), suppressWarnings(atlas_pull_occurrences(host = "test", since = since, quiet = TRUE)))
}

synonymy_tsv <- function(df) {
  con <- textConnection("out", "w", local = TRUE)
  utils::write.table(df, con, sep = "\t", row.names = FALSE, quote = FALSE, na = "")
  close(con)
  paste(out, collapse = "\n")
}

test_that("a pull folds by the list, keeps it beside the pull, and records which list it used", {
  records <- pull_records()
  with_data_dir({
    manifest <- pull_with_synonymy(records, serve(synonymy_answer()))
    pulled <- atlas_read_occurrences()
    expect_equal(sum(pulled$scientific_name == "Amanita sp. 'subvelatipes'"), 10L)
    expect_equal(sum(pulled$scientific_name == "Truncospora ohiensis"), 5L)
    expect_equal(sum(pulled$scientific_name == "Inocybe \"sp-IN23\""), 3L)
    expect_false(any(pulled$scientific_name %in% c("Perenniporia ohiensis", "Amanita \"multisquamosa-01\"")))
    expect_equal(manifest$synonymy$sha256, atlas_sha256(atlas_synonymy_path()))
    expect_equal(manifest$synonymy$status, "fetched")
    expect_equal(manifest$synonymy$folded_records, 9L)
    expect_equal(manifest$synonymy$folded_names, 2L)
    expect_equal(manifest$synonymy$usable, 2L)
    kept <- file.path(atlas_path("raw", "occurrences", manifest$stamp), "org-synonymy.json")
    expect_equal(atlas_sha256(kept), manifest$synonymy$sha256)
    expect_equal(jsonlite::fromJSON(atlas_path("occurrences", "latest.json"))$synonymy$sha256, manifest$synonymy$sha256)
    merges <- jsonlite::fromJSON(atlas_synonym_merges_path())
    expect_setequal(merges$earlier, c("Perenniporia ohiensis", "Amanita \"multisquamosa-01\""))
    expect_equal(unique(merges$snapshot_sha256), manifest$synonymy$sha256)
    expect_equal(length(jsonlite::fromJSON(atlas_name_merges_path())), 0L)
    # The folded taxon's records are the two names' records together.
    taxa <- jsonlite::fromJSON(atlas_path("occurrences", "taxa-latest.json"))
    expect_equal(taxa$records[taxa$scientific_name == "Amanita sp. 'subvelatipes'"], 10L)
    # Renames: each earlier name leads to its current name.
    renames <- atlas_read_renames()
    expect_equal(renames$to[renames$from == "Perenniporia ohiensis"], "Truncospora ohiensis")
    expect_equal(unique(renames$source), ATLAS_SYNONYMY_SOURCE)
    # The QA report notes the folds and stops nothing for them.
    qa <- jsonlite::fromJSON(atlas_qa_path())
    expect_equal(qa$checks$synonymy$value, 9L)
    expect_false(qa$checks$synonymy$stop)
    expect_null(qa$checks$synonymy$detail$warning)
    expect_false("synonymy" %in% qa$stops)
    # The published pull summary carries which list, and what it joined.
    expect_equal(atlas_release_pull_summary(atlas_read_manifest())$synonymy$sha256, manifest$synonymy$sha256)
  })
})

test_that("a pull whose list cannot be read keeps the held one, and with none folds nothing under a QA warning", {
  records <- pull_records()
  with_data_dir({
    first <- pull_with_synonymy(records, serve("Not Found", status = 404L))
    expect_equal(first$synonymy$status, "none")
    expect_equal(first$synonymy$folded_records, 0L)
    pulled <- atlas_read_occurrences()
    expect_true("Perenniporia ohiensis" %in% pulled$scientific_name)
    qa <- jsonlite::fromJSON(atlas_qa_path())
    expect_false(qa$checks$synonymy$stop)
    expect_match(qa$checks$synonymy$detail$warning, "no names were joined")
    expect_false("synonymy" %in% qa$stops)

    second <- pull_with_synonymy(records, serve(synonymy_answer()))
    third <- pull_with_synonymy(records, serve(simpleError("Timeout was reached")))
    expect_equal(third$synonymy$status, "held")
    expect_equal(third$synonymy$sha256, second$synonymy$sha256)
    expect_identical(third$fingerprint, second$fingerprint)
    expect_match(jsonlite::fromJSON(atlas_qa_path())$checks$synonymy$detail$warning, "folded by the list read")
  })
})

test_that("an incremental pull folds its own records by the same list", {
  records <- pull_records()
  with_data_dir({
    full <- pull_with_synonymy(records, serve(synonymy_answer()))
    later <- records[records$scientific_name %in% c("Perenniporia ohiensis", "Inocybe \"sp-IN23\""), ]
    since <- pull_with_synonymy(later, serve(synonymy_answer()), since = "2026-01-01")
    expect_equal(since$synonymy$sha256, full$synonymy$sha256)
    pulled <- atlas_read_occurrences()
    expect_equal(sort(unique(pulled$scientific_name)), c("Inocybe \"sp-IN23\"", "Truncospora ohiensis"))
  })
})

# ---- renames and plan reasons -------------------------------------------------------

test_that("a synonymy rename ranks after the log's and ahead of a guess", {
  existing <- data.frame(from = c("Perenniporia ohiensis", "Amanita \"multisquamosa-01\""),
                         to = c("Truncospora sp. 'X'", "Amanita sp. 'guess'"), records = 3L, moved = 3L,
                         seen = "2026-12-01", source = c("org", "detected"), change = c(812L, NA),
                         org_records_changed = c(3L, NA), stringsAsFactors = FALSE)
  occurrences <- atlas_apply_synonymy(
    synonymy_records(c("Perenniporia ohiensis", "Amanita \"multisquamosa-01\"", "Amanita sp. 'subvelatipes'")),
    folds_by()$map
  )
  merged <- atlas_merge_synonymy_renames(existing, atlas_synonymy_renames(occurrences),
                                         unique(occurrences$scientific_name))
  row <- function(name) merged[merged$from == name, ]
  expect_equal(row("Perenniporia ohiensis")$source, "org")
  expect_equal(row("Perenniporia ohiensis")$to, "Truncospora sp. 'X'")
  expect_equal(row("Amanita \"multisquamosa-01\"")$source, ATLAS_SYNONYMY_SOURCE)
  expect_equal(row("Amanita \"multisquamosa-01\"")$to, "Amanita sp. 'subvelatipes'")
  expect_equal(nrow(merged), 2L)
  # An old name resolves through it.
  resolved <- atlas_resolve_name("Amanita \"multisquamosa-01\"", unique(occurrences$scientific_name), merged)
  expect_equal(resolved$name, "Amanita sp. 'subvelatipes'")
  # The log's next merge keeps the synonymy's rows.
  again <- atlas_merge_org_renames(merged, merged[merged$source == "org", ], unique(occurrences$scientific_name))
  expect_equal(sort(again$source), sort(c("org", ATLAS_SYNONYMY_SOURCE)))
})

test_that("a taxon a fold joined since the base release's pull is planned with the reason", {
  occurrences <- atlas_apply_synonymy(
    synonymy_records(c("Perenniporia ohiensis", "Amanita \"multisquamosa-01\"", "Amanita sp. 'subvelatipes'", "X y")),
    folds_by()$map
  )
  reasons <- atlas_synonymy_reasons(occurrences, NULL)
  expect_equal(names(reasons), c("Amanita sp. 'subvelatipes'", "Truncospora ohiensis"))
  expect_equal(unname(reasons[[1]]), "refit: names joined by MycoMap synonymy")
  # A release whose pull joined the same names gives no reason; as read from the store or from disk.
  before <- list(list(earlier = "Perenniporia ohiensis", current = "Truncospora ohiensis"))
  expect_equal(names(atlas_synonymy_reasons(occurrences, before)), "Amanita sp. 'subvelatipes'")
  frame <- data.frame(earlier = "Amanita \"multisquamosa-01\"", current = "Amanita sp. 'subvelatipes'")
  expect_equal(names(atlas_synonymy_reasons(occurrences, frame)), "Truncospora ohiensis")
  joined <- atlas_join_reasons(c("Truncospora ohiensis" = "refit: name merged (org change 812)"), reasons)
  expect_equal(joined[["Truncospora ohiensis"]], "refit: name merged (org change 812); names joined by MycoMap synonymy")
  expect_equal(joined[["Amanita sp. 'subvelatipes'"]], "refit: names joined by MycoMap synonymy")
})

# ---- releases ---------------------------------------------------------------------

test_that("a release carries the fold report, and the archive gives it a place", {
  with_data_dir({
    atlas_write_json(list(), atlas_synonym_merges_path())
    expect_true("occurrences/synonym-merges.json" %in% atlas_release_files("draft"))
    plan <- atlas_archive_plan(c("occurrences/synonym-merges.json", "occurrences/name-merges.json"))
    expect_equal(plan$singles[["occurrences/synonym-merges.json"]], "synonym-merges.json")
  })
})

test_that("a record-named reading of a pull is not folded", {
  occurrences <- atlas_apply_synonymy(synonymy_records(c("Perenniporia ohiensis", "Truncospora ohiensis")),
                                      folds_by()$map)
  occurrences$record_name <- c("Perenniporia ohiensis", "Truncospora ohiensis")
  named <- atlas_record_named(occurrences)$occurrences
  expect_equal(named$scientific_name, c("Perenniporia ohiensis", "Truncospora ohiensis"))
})
