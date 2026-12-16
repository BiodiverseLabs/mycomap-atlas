# MycoMap synonymy: records under an earlier name are modelled under the name
# .org files them under now (Steve, 2026-12-10).
#
# .org keeps a synonym list: each earlier name, every writing of it .org
# knows, and the name or names its records belong under now, with chains
# already followed. Atlas folds spellings by itself (R/names.R) and reads
# .org's name-change log for renames .org made to records (R/namechanges.R),
# but a synonym that renamed no record reached neither: on live .org, 849
# green records sat under 163 retired names, and for 109 of them the current
# name had records too, so Atlas fitted two models for one taxon.
#
# So each pull reads the list (GET /api/species/synonymy, public, no key) and
# models a record whose name is an earlier name under its current name:
#
#   1. One to one only. An earlier name whose current names are more than one
#      taxon by atlas_name_key (Inocybe "sp-IN23" -> Inocybe cervicolor and
#      Inosperma sp. 'IN05') is a split, and stays as it is.
#   2. Species level only. The earlier name and the current name must both be
#      names Atlas models (atlas_modelled_name): nothing folds onto a genus.
#   3. A record matches by atlas_name_key against every writing of the
#      earlier name, because Atlas's own key does not join Amanita
#      "multisquamosa-01" and Amanita sp. 'multisquamosa-01'.
#   4. Reproducible. The list a pull used is kept beside it (the pull's raw
#      directory and occurrences/org-synonymy.json), its sha256 is in the
#      pull's manifest, and the fold happens when the pull is made, never
#      when a pull is read: a pull means what it meant the day it was made.
#   5. Reading the list never fails the pull. A failed read, an answer that is
#      not the list, or one with fewer than half the held list's names keeps
#      the held list; with none held, nothing is folded, and the pull's QA
#      report says so (a warning, not a stop).
#
# A folded record keeps its own spelling in original_name, and the current
# name in synonymy_name; atlas_canonicalise_occurrences models it under
# synonymy_name. A pull made before this has no synonymy_name and is read as
# it was made.

ATLAS_SYNONYMY_URL <- "https://mycomap.org/api/species/synonymy"
ATLAS_SYNONYMY_USER_AGENT <- "MycoMap Atlas pull (mycomap.org)"
ATLAS_SYNONYMY_TIMEOUT <- 60
ATLAS_SYNONYMY_FIELD <- "synonymy_name"
ATLAS_SYNONYMY_SOURCE <- "org-synonymy"
ATLAS_SYNONYMY_REASON <- "refit: names joined by MycoMap synonymy"

#' Where the list the last pull used is kept, beside the pull.
atlas_synonymy_path <- function() {
  atlas_path("occurrences", "org-synonymy.json")
}

#' Where the folds of the current pull are reported; releases carry it.
atlas_synonym_merges_path <- function() {
  atlas_path("occurrences", "synonym-merges.json")
}

#' The address the list is read from: ATLAS_SYNONYMY_URL when set, where
#' "off" reads nothing and keeps the held list (the test suite runs so).
atlas_synonymy_url <- function() {
  url <- Sys.getenv("ATLAS_SYNONYMY_URL", unset = "")
  if (nzchar(url)) url else ATLAS_SYNONYMY_URL
}

#' One GET of the list: the status and the body as text. One request, a
#' timeout, no retry.
atlas_synonymy_http <- function(url, timeout = ATLAS_SYNONYMY_TIMEOUT) {
  if (!requireNamespace("curl", quietly = TRUE)) stop("the curl package is not installed", call. = FALSE)
  handle <- curl::new_handle()
  curl::handle_setopt(handle, connecttimeout = 20, timeout = timeout, followlocation = TRUE)
  curl::handle_setheaders(handle, "User-Agent" = ATLAS_SYNONYMY_USER_AGENT, "Accept" = "application/json")
  response <- curl::curl_fetch_memory(url, handle = handle)
  body <- rawToChar(response$content)
  Encoding(body) <- "UTF-8"
  list(status = response$status_code, body = body)
}

#' An entry of the list as kept: earlierName, writings (earlierName first,
#' then every other writing, absent meaning none), currentNames, sources,
#' kind and changedAt. NULL for an entry with no earlier name.
atlas_synonymy_entry <- function(x) {
  if (!is.list(x)) return(NULL)
  text <- function(v) {
    v <- unlist(v, use.names = FALSE)
    v <- as.character(v[!is.na(v)])
    v[nzchar(trimws(v))]
  }
  first <- function(v) {
    v <- text(v)
    if (length(v)) v[[1]] else NA_character_
  }
  earlier <- text(x$earlierName)
  if (length(earlier) != 1L) return(NULL)
  list(earlierName = earlier, writings = unique(c(earlier, text(x$writings))),
       currentNames = unique(text(x$currentNames)), sources = text(x$sources),
       kind = first(x$kind), changedAt = first(x$changedAt))
}

#' The list from an answer's text, its entries as kept. Stops when the text
#' is not JSON or not the list.
atlas_synonymy_parse <- function(text) {
  answer <- tryCatch(jsonlite::fromJSON(text, simplifyVector = FALSE),
                     error = function(e) stop("the answer is not JSON", call. = FALSE))
  if (!is.list(answer) || is.null(names(answer)) || !is.list(answer$names)) {
    stop("the answer has no list of names", call. = FALSE)
  }
  entries <- Filter(Negate(is.null), lapply(answer$names, atlas_synonymy_entry))
  generated <- unlist(answer$generatedAt)
  list(generatedAt = if (length(generated)) as.character(generated[[1]]) else NA_character_,
       count = length(entries), names = entries)
}

#' The held list, or NULL when there is none or it cannot be read.
atlas_read_synonymy <- function(path = atlas_synonymy_path()) {
  if (!file.exists(path)) return(NULL)
  tryCatch({
    held <- jsonlite::fromJSON(path, simplifyVector = FALSE)
    entries <- Filter(Negate(is.null), lapply(held$names %||% list(), atlas_synonymy_entry))
    scalar <- function(v) if (length(unlist(v))) as.character(unlist(v)[[1]]) else NA_character_
    list(generatedAt = scalar(held$generatedAt), fetchedAt = scalar(held$fetchedAt), url = scalar(held$url),
         count = length(entries), names = entries)
  }, error = function(e) NULL)
}

#' Write a list as kept, its vectors as arrays whatever their length.
atlas_write_synonymy <- function(snapshot, path = atlas_synonymy_path()) {
  arrays <- lapply(snapshot$names, function(e) {
    e$writings <- I(e$writings)
    e$currentNames <- I(e$currentNames)
    e$sources <- I(e$sources)
    e
  })
  atlas_write_json(list(generatedAt = snapshot$generatedAt, fetchedAt = snapshot$fetchedAt, url = snapshot$url,
                        count = length(arrays), names = arrays), path)
}

#' Read the list for a pull, never failing it. Returns the list used (NULL
#' when there is none) and what the manifest says about it: status
#' ("fetched", "unchanged", "held" or "none"), why when not fetched, and the
#' list's sha256, generatedAt, fetchedAt and size. A list equal to the held
#' one leaves the held file as it is, so its sha256 moves only when the list
#' does.
atlas_pull_synonymy <- function(fetch = atlas_synonymy_http, url = atlas_synonymy_url(),
                                path = atlas_synonymy_path(), now = Sys.time(), quiet = FALSE) {
  held <- atlas_read_synonymy(path)
  fetched_at <- format(now, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  why <- tryCatch({
    if (identical(url, "off")) stop("reading the list is off (ATLAS_SYNONYMY_URL=off)", call. = FALSE)
    answer <- fetch(url)
    status <- as.integer(answer$status %||% NA_integer_)
    if (is.na(status) || status != 200L) stop("mycomap.org answered HTTP ", status, call. = FALSE)
    fresh <- atlas_synonymy_parse(answer$body)
    if (!fresh$count) stop("the answer lists no names", call. = FALSE)
    if (!is.null(held) && fresh$count * 2 < held$count) {
      stop("the answer lists ", fresh$count, " names against ", held$count, " held", call. = FALSE)
    }
    if (!is.null(held) && identical(fresh$names, held$names)) {
      "unchanged"
    } else {
      fresh$fetchedAt <- fetched_at
      fresh$url <- url
      atlas_write_synonymy(fresh, path)
      held <- atlas_read_synonymy(path)
      "fetched"
    }
  }, error = function(e) e)
  failed <- inherits(why, "error")
  status <- if (!failed) why else if (is.null(held)) "none" else "held"
  info <- list(status = status, why = if (failed) conditionMessage(why) else NA_character_, url = url,
               sha256 = if (!is.null(held)) atlas_sha256(path) else NA_character_,
               generated_at = held$generatedAt %||% NA_character_,
               fetched_at = held$fetchedAt %||% NA_character_,
               names = held$count %||% 0L)
  if (!isTRUE(quiet)) {
    message("MycoMap synonymy: ", switch(status,
      fetched = sprintf("read %d names", held$count),
      unchanged = sprintf("%d names, unchanged", held$count),
      held = sprintf("not read (%s); keeping the list read %s", info$why, info$fetched_at),
      none = sprintf("not read (%s), and none held: no names are joined", info$why)))
  }
  list(snapshot = held, info = info)
}

#' Which entries of the list a pull can use (rules 1-3 above), and the
#' writings it matches. Returns map, one row per writing key (key, earlier,
#' current: the earlier name and the current name as .org writes them), and
#' entries, one row per entry (earlier, current, use, reason).
atlas_synonymy_map <- function(entries) {
  empty_map <- data.frame(key = character(), earlier = character(), current = character(),
                          stringsAsFactors = FALSE)
  empty_entries <- data.frame(earlier = character(), current = character(), use = logical(),
                              reason = character(), stringsAsFactors = FALSE)
  entries <- Filter(Negate(is.null), lapply(entries %||% list(), atlas_synonymy_entry))
  if (!length(entries)) return(list(map = empty_map, entries = empty_entries))
  earlier <- vapply(entries, function(e) e$earlierName, "")
  current <- vapply(entries, function(e) if (length(e$currentNames)) e$currentNames[[1]] else NA_character_, "")
  reason <- rep(NA_character_, length(entries))
  set <- function(hit, why) reason[is.na(reason) & hit] <<- why
  set(is.na(current), "no current name")
  set(vapply(entries, function(e) length(unique(atlas_name_key(e$currentNames))) > 1L, TRUE),
      "its current names are more than one taxon")
  set(!atlas_modelled_name(earlier), "the earlier name is not a name Atlas models")
  set(!atlas_modelled_name(current), "the current name is not a name Atlas models")
  current_key <- ifelse(is.na(current), NA_character_, atlas_name_key(ifelse(is.na(current), "", current)))
  # Each candidate's writings that a pull could hold, by key.
  writing_keys <- lapply(entries, function(e) {
    w <- e$writings[atlas_modelled_name(e$writings)]
    unique(atlas_name_key(w))
  })
  for (i in which(is.na(reason))) writing_keys[[i]] <- setdiff(writing_keys[[i]], current_key[[i]])
  set(lengths(writing_keys) == 0L, "a spelling of its current name, which Atlas joins anyway")
  # .org follows chains itself: a current name that is also an earlier one
  # would chain or loop, so it is left alone.
  candidate <- is.na(reason)
  set(current_key %in% unlist(writing_keys[candidate]), "its current name is itself an earlier name")
  # A writing two entries file under different taxa is no one-to-one fold.
  candidate <- which(is.na(reason))
  pairs <- data.frame(entry = rep(candidate, lengths(writing_keys[candidate])),
                      key = unlist(writing_keys[candidate]), stringsAsFactors = FALSE)
  pairs$target <- current_key[pairs$entry]
  targets <- tapply(pairs$target, pairs$key, function(t) length(unique(t)))
  torn <- names(targets)[targets > 1L]
  set(seq_along(entries) %in% pairs$entry[pairs$key %in% torn], "a writing is filed under two current names")

  use <- is.na(reason)
  listed <- data.frame(earlier = earlier, current = vapply(entries, function(e) paste(e$currentNames, collapse = " | "), ""),
                       use = use, reason = ifelse(use, "", reason), stringsAsFactors = FALSE)
  if (!any(use)) return(list(map = empty_map, entries = listed))
  map <- data.frame(key = unlist(writing_keys[use]), stringsAsFactors = FALSE)
  owner <- rep(which(use), lengths(writing_keys[use]))
  map$earlier <- earlier[owner]
  map$current <- current[owner]
  map <- map[!duplicated(map$key), , drop = FALSE]
  map <- map[order(map$key), , drop = FALSE]
  rownames(map) <- NULL
  list(map = map, entries = listed)
}

#' Records with each name the map files under a current name modelled under
#' it: synonymy_name set to the current name, in the spelling the pull's
#' other records of that taxon use most (or .org's when it has none), the
#' record's own spelling kept in original_name. Matches each record's own
#' spelling, so applying it twice changes nothing; an empty map folds
#' nothing.
atlas_apply_synonymy <- function(occurrences, map) {
  if (!nrow(occurrences)) {
    occurrences[[ATLAS_SYNONYMY_FIELD]] <- character()
    return(occurrences)
  }
  original <- if ("original_name" %in% names(occurrences)) occurrences$original_name else occurrences$scientific_name
  target <- rep(NA_character_, length(original))
  if (!is.null(map) && nrow(map)) {
    spellings <- unique(original)
    target <- map$current[match(atlas_name_key(spellings), map$key)][match(original, spellings)]
    folded <- !is.na(target)
    if (any(folded)) {
      # The spelling the pull models each current name under, from the
      # records already under it.
      others <- original[!folded]
      spelled <- if (length(others)) atlas_canonical_names(others) else character()
      by_key <- stats::setNames(unname(spelled), atlas_name_key(names(spelled)))
      own <- unname(by_key[atlas_name_key(target[folded])])
      target[folded] <- ifelse(is.na(own), target[folded], own)
    }
  }
  occurrences$original_name <- original
  occurrences[[ATLAS_SYNONYMY_FIELD]] <- target
  atlas_canonicalise_occurrences(occurrences)
}

#' The folds a pull holds: one row per earlier name as the records spell it,
#' the name they are modelled under, their count, and the list's sha256.
atlas_synonym_merges <- function(occurrences, sha256 = NA_character_) {
  empty <- data.frame(earlier = character(), current = character(), records = integer(),
                      snapshot_sha256 = character(), stringsAsFactors = FALSE)
  if (!nrow(occurrences) || !ATLAS_SYNONYMY_FIELD %in% names(occurrences)) return(empty)
  folded <- occurrences[!is.na(occurrences[[ATLAS_SYNONYMY_FIELD]]), , drop = FALSE]
  if (!nrow(folded)) return(empty)
  counts <- stats::aggregate(list(records = rep(1L, nrow(folded))),
                             by = list(earlier = folded$original_name, current = folded$scientific_name), FUN = sum)
  counts$snapshot_sha256 <- as.character(sha256 %||% NA_character_)
  counts <- counts[order(counts$current, counts$earlier), , drop = FALSE]
  rownames(counts) <- NULL
  counts
}

#' Write the fold report for a pull, with the sha256 of the list it used.
atlas_write_synonym_merges <- function(occurrences, sha256 = NA_character_) {
  merges <- atlas_synonym_merges(occurrences, sha256)
  atlas_write_json(merges, atlas_synonym_merges_path())
  invisible(merges)
}

#' What a pull's manifest says about its folds: the list's own fields, how
#' many entries it could use and why the rest were not, how many names and
#' records were folded, and each earlier name joined to its current name.
atlas_synonymy_manifest <- function(info, built, occurrences) {
  merges <- atlas_synonym_merges(occurrences, info$sha256)
  skipped <- built$entries$reason[!built$entries$use]
  c(info, list(
    usable = sum(built$entries$use),
    skipped = if (length(skipped)) as.list(table(skipped)) else list(),
    folded_names = nrow(merges),
    folded_records = sum(merges$records),
    joined = unique(merges[, c("earlier", "current"), drop = FALSE])
  ))
}

# ---- renames ----------------------------------------------------------------

#' A pull's folds as renames.json rows (source "org-synonymy"): an earlier
#' name leads to the name its records are modelled under now.
atlas_synonymy_renames <- function(occurrences, seen = format(Sys.Date())) {
  merges <- atlas_synonym_merges(occurrences)
  if (!nrow(merges)) {
    return(data.frame(from = character(), to = character(), records = integer(), moved = integer(),
                      seen = character(), source = character(), change = integer(),
                      org_records_changed = integer(), stringsAsFactors = FALSE))
  }
  data.frame(from = merges$earlier, to = merges$current, records = merges$records, moved = merges$records,
             seen = seen, source = ATLAS_SYNONYMY_SOURCE, change = NA_integer_, org_records_changed = NA_integer_,
             stringsAsFactors = FALSE)
}

#' Renames with the synonymy's rows in place: after the log's ("org") rows,
#' ahead of guessed ("detected") ones. A row for an earlier name the log has
#' spoken for is not added; a guessed row for one the synonymy has is
#' replaced; earlier synonymy rows stay for old links, unless the name is
#' modelled again.
atlas_merge_synonymy_renames <- function(existing, synonymy, current_names) {
  columns <- c("from", "to", "records", "moved", "seen", "source", "change", "org_records_changed")
  shape <- function(x, source) {
    if (is.null(x) || !NROW(x)) return(NULL)
    x <- as.data.frame(x, stringsAsFactors = FALSE)
    if (is.null(x$source)) x$source <- source
    x$source[is.na(x$source)] <- source
    if (is.null(x$change)) x$change <- NA_integer_
    if (is.null(x$org_records_changed)) x$org_records_changed <- NA_integer_
    x[, columns, drop = FALSE]
  }
  existing <- shape(existing, "detected")
  synonymy <- shape(synonymy, ATLAS_SYNONYMY_SOURCE)
  if (!is.null(existing) && !is.null(synonymy)) {
    org <- existing$source == "org"
    synonymy <- synonymy[!atlas_name_key(synonymy$from) %in% atlas_name_key(existing$from[org]), , drop = FALSE]
    existing <- existing[org | !atlas_name_key(existing$from) %in% atlas_name_key(synonymy$from), , drop = FALSE]
  }
  out <- rbind(existing, synonymy)
  if (is.null(out) || !nrow(out)) return(atlas_merge_org_renames(NULL, NULL, current_names))
  out <- out[!atlas_name_key(out$from) %in% atlas_name_key(current_names), , drop = FALSE]
  out <- out[order(out$from), , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' Put a full pull's folds into renames.json. Never fails the pull.
atlas_record_synonymy_renames <- function(occurrences, path = atlas_renames_path(), quiet = FALSE) {
  tryCatch({
    merged <- atlas_merge_synonymy_renames(atlas_read_renames(path), atlas_synonymy_renames(occurrences),
                                           unique(occurrences$scientific_name))
    atlas_write_json(merged, path)
    invisible(merged)
  }, error = function(e) {
    if (!isTRUE(quiet)) message("renames from MycoMap synonymy not recorded: ", conditionMessage(e))
    invisible(NULL)
  })
}

# ---- plan reasons -------------------------------------------------------------

#' Why each taxon a fold joined since the base release's pull is refitted: a
#' named vector, taxon to ATLAS_SYNONYMY_REASON. A fold is new when the base
#' release's pull did not join the same earlier name to the same taxon
#' (before: its pull summary's synonymy$joined; NULL for a pull made before
#' folds). Only a reason: the record-set fingerprint forces the refit.
atlas_synonymy_reasons <- function(occurrences, before = NULL) {
  none <- stats::setNames(character(), character())
  merges <- atlas_synonym_merges(occurrences)
  if (!nrow(merges)) return(none)
  rows <- if (is.data.frame(before)) before else if (length(before)) {
    do.call(rbind, lapply(before, function(r) data.frame(earlier = as.character(unlist(r$earlier))[1],
                                                         current = as.character(unlist(r$current))[1],
                                                         stringsAsFactors = FALSE)))
  }
  pair <- function(e, c) paste(atlas_name_key(e), atlas_name_key(c), sep = "\x1f")
  known <- if (!is.null(rows) && nrow(rows)) pair(rows$earlier, rows$current) else character()
  taxa <- sort(unique(merges$current[!pair(merges$earlier, merges$current) %in% known]))
  stats::setNames(rep(ATLAS_SYNONYMY_REASON, length(taxa)), taxa)
}

#' Two sets of plan reasons as one: a taxon with both gets both, joined.
atlas_join_reasons <- function(a, b) {
  taxa <- union(names(a), names(b))
  out <- vapply(taxa, function(t) {
    x <- c(if (!is.na(a[t])) a[[t]], if (!is.na(b[t])) b[[t]])
    paste0("refit: ", paste(sub("^refit: ", "", x), collapse = "; "))
  }, "")
  stats::setNames(unname(out), taxa)
}
