# No test reads mycomap.org: a pull made in a test reads no synonym list
# unless the test hands it one (atlas_pull_synonymy's fetch).
Sys.setenv(ATLAS_SYNONYMY_URL = "off")

# Entries of .org's synonym list, as GET /api/species/synonymy gives them, from
# real cases on live .org (2026-12-10).
synonymy_fixture <- function() {
  list(
    list(earlierName = "Amanita \"multisquamosa-01\"",
         writings = list("Amanita \"multisquamosa-01\"", "Amanita sp. 'multisquamosa-01'"),
         currentNames = list("Amanita sp. 'subvelatipes'"), sources = list("mycomap"), kind = NULL, changedAt = NULL),
    list(earlierName = "Perenniporia ohiensis", writings = list("Perenniporia ohiensis"),
         currentNames = list("Truncospora ohiensis"), sources = list("mycomap"), kind = NULL, changedAt = NULL),
    # Two-way: a split, never folded.
    list(earlierName = "Inocybe \"sp-IN23\"", writings = list("Inocybe \"sp-IN23\""),
         currentNames = list("Inocybe cervicolor", "Inosperma sp. 'IN05'"), sources = list("mycomap"),
         kind = NULL, changedAt = NULL),
    # Two writings of a current name that Atlas's key keeps apart: a split too.
    list(earlierName = "Phaeocollybia \"sp-NY01\"", writings = list("Phaeocollybia \"sp-NY01\""),
         currentNames = list("Phaeocollybia laterarius", "Phaeocollybia lateraria"), sources = list("mycomap"),
         kind = NULL, changedAt = NULL),
    # Onto a genus: not species level.
    list(earlierName = "Mycena sp. 'PNW99'", writings = list("Mycena sp. 'PNW99'"),
         currentNames = list("Mycena"), sources = list("name_update"), kind = "merge",
         changedAt = "2026-12-01T00:00:00.000Z")
  )
}

# The list's answer as text, with n names.
synonymy_answer <- function(entries = synonymy_fixture(), generated = "2026-12-10T12:00:00.000Z") {
  as.character(jsonlite::toJSON(list(generatedAt = generated, count = length(entries), names = entries),
                                auto_unbox = TRUE, null = "null"))
}
