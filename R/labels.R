# The name a record is modelled under: the DNA's, not the record's.
#
# A green record's name on .org is the .com record name, and that name is
# often never updated after the sequence is named: a record still called
# Tubaria sp. 'IN01' whose approved sequences say Tubaria hiemalis, a
# "Polyporales" record with Trametes gibbosa sequences. MycoMap Vision trained
# and benchmarked on the record name and had to rebuild its answer key from the
# sequences (2026-10-08). Of 158,581 green North American records with
# coordinates on 2026-10-08, the record name was another species or genus
# than the DNA's for 4,878 (3.1%), 2,426 had approved sequences that disagree,
# and 89 taxa reach ten records only under the DNA name, Tubaria hiemalis
# (187) the largest.
#
# So a record takes the single name of its approved, named sequences, after
# spelling differences (R/names.R atlas_name_key). Two different names, or a
# one-word sequence name, leave the record out: the DNA does not settle which
# species it is. A record with no approved named sequence that .org can link
# is left out too (Steve, 2026-10-11): only a name the DNA gives is modelled.
# Most such records are Mushroom Observer, MyCoPortal and GenBank records
# whose sequences .org cannot yet join to them, not records without DNA, so
# they come back as those joins are built.

# What a record with no approved named sequence .org can link does: keep its
# record name ("keep") or leave the pull ("drop").
ATLAS_NO_SEQUENCE_NAME <- "drop"

# The linked_observations database that holds iNaturalist observations.
ATLAS_LINKED_INAT_DATABASE <- 43L

# The sequence category that is .com's ONT Trashcan: reads set aside, which
# the mirror still marks approved (180,631 of 181,871 on 2026-10-13). Their
# names say nothing about the record, yet they named 380 records on their own
# and put 2,023 more among those whose sequences disagree (the data inputs
# lane, read-only on prod). A sequence in it never names a record (Steve,
# 2026-10-13, from the next pull; the frozen 2026-10-12 pull keeps them).
ATLAS_TRASH_SEQUENCE_CATEGORY <- 169L

# Nor does a sequence .com flags as a contaminant (its "non-target" flag:
# another organism than the record's, such as the Bacillus mycoides read on
# iNaturalist 292971948). .org keeps .com's flags as JSON on the sequence,
# contaminant set as true or 1 (31,130 approved sequences on 2026-10-13), and
# its own validation already leaves them out; Atlas named records by them.
# Nor one .com flags "wrong": associated with the wrong observation or
# specimen, which "are generally excluded from any future use" (Steve).
# From the next pull (Steve, 2026-10-13).

# How a .org source is written in a sequence's observation key ("inat:123").
ATLAS_SEQUENCE_KEY_PREFIXES <- c(
  "iNaturalist" = "inat", "MO Observations" = "mo", "MycoPortal" = "mp",
  "MyCoPortal" = "mp", "Sequences" = "seq", "GenBank Accessions" = "gb"
)

ATLAS_LABEL_SAME <- "sequence name is the record name"
ATLAS_LABEL_SPELLING <- "record name differs in writing only"
ATLAS_LABEL_RECORD_GENUS <- "record name is one word, the sequence names a species"
ATLAS_LABEL_OTHER_SPECIES <- "record name is another species of the genus"
ATLAS_LABEL_OTHER_GENUS <- "record name is in another genus"
ATLAS_LABEL_SEQUENCE_GENUS <- "sequence name is one word (left out)"
ATLAS_LABEL_DISAGREE <- "sequences disagree (left out)"
ATLAS_LABEL_NONE <- "no approved named sequence"
ATLAS_LABEL_STATUSES <- c(
  ATLAS_LABEL_SAME, ATLAS_LABEL_SPELLING, ATLAS_LABEL_RECORD_GENUS,
  ATLAS_LABEL_OTHER_SPECIES, ATLAS_LABEL_OTHER_GENUS, ATLAS_LABEL_SEQUENCE_GENUS,
  ATLAS_LABEL_DISAGREE, ATLAS_LABEL_NONE
)

#' The approved, named sequences of the green records with ids first_id to
#' last_id: one row per record and name. A sequence is the record's when its
#' observation key names the record, or, for an iNaturalist record, when it
#' hangs off a .com record linked to the observation (the join Vision's answer
#' key uses; the key alone misses about one iNat record in five hundred).
#'
#' One join per source, each on a plain key ('inat:' || o.observation_id for
#' iNaturalist), so every arm can use sequences_observation_idx. A single join
#' on a CASE of o.source cannot use it, and on 2026-10-29 it reached atlas_ro's
#' 60 s limit on a 10,000-record window (E16); per source, a 6,000-record
#' window took 1.8 to 3.5 s on prod. A source with no key prefix names nothing.
atlas_sequence_names_sql <- function(first_id, last_id) {
  stopifnot(length(first_id) == 1, is.numeric(first_id), length(last_id) == 1,
            is.numeric(last_id), first_id <= last_id)
  statuses <- paste(
    "coalesce(o.validation_status_1, '')",
    "coalesce(o.validation_status_2, '')",
    "coalesce(o.validation_status_3, '')",
    sep = ", "
  )
  where <- sprintf(
    paste("o.id >= %d AND o.id <= %d AND 'yes' IN (%s) AND s.approved = 1",
          "AND coalesce(s.category_id, 0) <> %d",
          "AND coalesce(s.flags ->> 'contaminant', '') NOT IN ('true', '1')",
          "AND coalesce(s.flags ->> 'wrong', '') NOT IN ('true', '1')",
          "AND btrim(coalesce(s.species_name, '')) <> ''"),
    as.integer(first_id), as.integer(last_id), statuses, ATLAS_TRASH_SEQUENCE_CATEGORY
  )
  by_key <- sprintf(
    "SELECT o.id, s.species_name FROM observations o
     JOIN sequences s ON s.observation = '%s:' || o.observation_id
     WHERE o.source = '%s' AND %s",
    ATLAS_SEQUENCE_KEY_PREFIXES, names(ATLAS_SEQUENCE_KEY_PREFIXES), where
  )
  linked <- sprintf(
    "SELECT o.id, s.species_name FROM observations o
     JOIN linked_observations l ON l.database_id = %d AND l.external_id = o.observation_id
     JOIN sequences s ON s.com_inat_record_id = l.record_id
     WHERE o.source = 'iNaturalist' AND %s",
    ATLAS_LINKED_INAT_DATABASE, where
  )
  # UNION, as before: one row per record and name, however many arms find it.
  atlas_one_line(paste(c(by_key, linked), collapse = " UNION "))
}

#' Is a name one Atlas can model: a species-level name, provisional temp codes
#' included, not a placeholder or a bare "Genus sp."?
atlas_species_level <- function(names) {
  x <- trimws(as.character(names))
  ok <- !is.na(x) & nzchar(x) & !(x %in% c("Fungi", "Unknown"))
  ok & grepl(" ", x, fixed = TRUE) & !grepl(" sp[.]?$", tolower(x))
}

# Names with a space that are still no species (Steve, 2026-11-05, from the next
# pull; the frozen release keeps them). In its 16,252 taxa: 29 ranks above a species
# (35 records), such as Amanita sect. Vaginatae, and 7 names that are no taxon or
# only a genus (9 records). None had a model. These leave the pull beside a bare
# "Genus sp.", counted by name in the labels audit.
ATLAS_NOT_SPECIES_RANK <- "a rank above species"
ATLAS_NOT_SPECIES_TAXON <- "not a species name"
# Names that are no species and that no pattern below can tell from one.
ATLAS_NOT_SPECIES_NAMES <- c("Billie Jean", "Amanita Pers.", "Suillus Gray")

#' Why a name with a space is still not a species: ATLAS_NOT_SPECIES_RANK,
#' ATLAS_NOT_SPECIES_TAXON, or NA for a name that may be one.
atlas_not_species <- function(names) {
  x <- trimws(as.character(names))
  rank <- grepl(" (sect|subsect|subg|subgen|ser)[.] ", x) | grepl("^(Subgenus|Section|Series|Family|Order|Class|Complex) ", x)
  taxon <- x %in% ATLAS_NOT_SPECIES_NAMES | grepl("mix-?up", x, ignore.case = TRUE) | grepl("^uncultured ", x, ignore.case = TRUE)
  ifelse(rank, ATLAS_NOT_SPECIES_RANK, ifelse(taxon, ATLAS_NOT_SPECIES_TAXON, NA_character_))
}

#' Is a name the pull models: species level, and not one of the names above?
#' E9's comparison keeps atlas_species_level alone (atlas_e9_modelled): it read
#' the frozen pull as registered.
atlas_modelled_name <- function(names) {
  atlas_species_level(names) & is.na(atlas_not_species(names))
}

#' The DNA name of each record and how it relates to the record name.
#'
#' record_names: one per record. sequence_names: a list, one character vector
#' per record, of its approved sequences' names (empty when none). Returns a
#' data frame with name (NA when the record is left out) and status (one of
#' ATLAS_LABEL_STATUSES).
atlas_dna_names <- function(record_names, sequence_names,
                            no_sequence = ATLAS_NO_SEQUENCE_NAME) {
  no_sequence <- match.arg(no_sequence, c("keep", "drop"))
  stopifnot(length(record_names) == length(sequence_names))
  one <- function(record, seqs) {
    seqs <- trimws(as.character(seqs))
    seqs <- sort(unique(seqs[!is.na(seqs) & nzchar(seqs)]))
    if (!length(seqs)) {
      return(c(if (identical(no_sequence, "keep")) record else NA_character_, ATLAS_LABEL_NONE))
    }
    if (length(unique(atlas_name_key(seqs))) > 1L) return(c(NA_character_, ATLAS_LABEL_DISAGREE))
    record <- trimws(as.character(record))
    # The record's spelling when a sequence uses it; R/names.R later models
    # every spelling of a taxon under the one most records use.
    name <- if (!is.na(record) && record %in% seqs) record else seqs[[1]]
    if (!grepl(" ", name, fixed = TRUE)) return(c(NA_character_, ATLAS_LABEL_SEQUENCE_GENUS))
    status <- if (is.na(record) || !nzchar(record) || !grepl(" ", record, fixed = TRUE)) {
      ATLAS_LABEL_RECORD_GENUS
    } else if (identical(record, name)) {
      ATLAS_LABEL_SAME
    } else if (identical(atlas_name_key(record), atlas_name_key(name))) {
      ATLAS_LABEL_SPELLING
    } else if (!identical(tolower(sub(" .*$", "", record)), tolower(sub(" .*$", "", name)))) {
      ATLAS_LABEL_OTHER_GENUS
    } else {
      ATLAS_LABEL_OTHER_SPECIES
    }
    c(name, status)
  }
  out <- mapply(one, as.character(record_names), sequence_names, USE.NAMES = FALSE)
  if (!length(record_names)) return(data.frame(name = character(), status = character()))
  data.frame(name = out[1, ], status = out[2, ], stringsAsFactors = FALSE)
}

#' A page of the pull named by its DNA: scientific_name becomes the DNA name,
#' record_name keeps .org's, and name_status says how they relate. A record
#' the DNA does not name gets no scientific_name, and the pull leaves it out
#' (atlas_species_level). names: the answer of
#' atlas_sequence_names_sql (columns id, species_name).
atlas_label_occurrences <- function(page, names, no_sequence = ATLAS_NO_SEQUENCE_NAME) {
  if (!nrow(page)) {
    page$record_name <- character()
    page$name_status <- character()
    return(page)
  }
  by_id <- if (nrow(names)) split(names$species_name, names$id) else list()
  seqs <- lapply(as.character(page$id), function(id) by_id[[id]] %||% character())
  labels <- atlas_dna_names(page$scientific_name, seqs, no_sequence = no_sequence)
  page$record_name <- page$scientific_name
  page$scientific_name <- labels$name
  page$name_status <- labels$status
  page
}

#' How the pull's names came out: records per status and source, and the
#' commonest record-name to DNA-name changes. Names only, no coordinates.
atlas_label_audit <- function(labelled, top = 50L, modelled = atlas_modelled_name) {
  status <- factor(labelled$name_status, levels = ATLAS_LABEL_STATUSES)
  by_status <- as.data.frame(table(status = status), stringsAsFactors = FALSE)
  names(by_status)[2] <- "records"
  by_source <- as.data.frame(table(status = status, source = labelled$source),
                             stringsAsFactors = FALSE)
  names(by_source)[3] <- "records"
  by_source <- by_source[by_source$records > 0, , drop = FALSE]
  moved <- labelled[labelled$name_status %in% c(ATLAS_LABEL_OTHER_SPECIES, ATLAS_LABEL_OTHER_GENUS),
                    c("record_name", "scientific_name"), drop = FALSE]
  changes <- if (nrow(moved)) {
    counts <- stats::aggregate(list(records = rep(1L, nrow(moved))),
                               by = list(record_name = moved$record_name,
                                         dna_name = moved$scientific_name), FUN = sum)
    utils::head(counts[order(-counts$records, counts$record_name), , drop = FALSE], top)
  } else {
    data.frame(record_name = character(), dna_name = character(), records = integer())
  }
  rownames(changes) <- NULL
  # The names below species that left, each counted.
  speciesish <- atlas_species_level(labelled$scientific_name)
  not_species <- atlas_not_species(labelled$scientific_name)
  gone <- as.character(labelled$scientific_name)[speciesish & !is.na(not_species) & !modelled(labelled$scientific_name)]
  gone_names <- sort(unique(gone))
  list(
    rule = paste("a record is named by the single name of its approved .com sequences;",
                 "disagreeing or one-word sequence names leave it out; with none it",
                 sprintf("is %s", if (identical(ATLAS_NO_SEQUENCE_NAME, "keep")) "kept under its record name" else "left out")),
    pulled = nrow(labelled),
    modelled = sum(modelled(labelled$scientific_name)),
    not_species = list(
      records = length(gone),
      names = data.frame(name = gone_names, why = atlas_not_species(gone_names),
                         records = as.integer(table(factor(gone, levels = gone_names))), stringsAsFactors = FALSE)
    ),
    by_status = by_status,
    by_source = by_source,
    changes = changes
  )
}

#' Where the audit of the last pull's names is written.
atlas_label_audit_path <- function() {
  atlas_path("occurrences", "labels-latest.json")
}
