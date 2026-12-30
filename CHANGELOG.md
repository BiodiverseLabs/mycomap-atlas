# Changelog

What changed for people who read Atlas's maps or call its API. The API is in
beta, versioned `0.1.0-dev` in [`inst/api/openapi.json`](inst/api/openapi.json);
a breaking change to it is announced here and on the Developers page at least
30 days before it ships. Commits carry the full reasoning; this file says what
changed and what it means for you.

## Unreleased

### API

- **`GET /api/taxa/{name}/ensemble.png?view=full`** answers a combined map
  without a full view with why, worded as the taxon page words it: every model
  has its full view and the combined map's comes with the next rebuild of the
  maps, or the models whose next fit it waits for. A taxon with no combined
  map is told so. Wording only.
- **`GET /api/downloads`** no longer lists a draft deleted on Zenodo. Each
  version may now carry `drafted_at`, `title` and `published_by`, and each
  file its `md5`. Added fields.
- **Removed: each taxon's `fingerprint` and each model's `seed`**, for privacy,
  without the usual 30 days' notice.
- **`GET /api/taxa/{name}/card.jpg`** is new: a species' link-preview card,
  a 1200 x 630 JPEG with its name, its record count and its map (the one
  `best-map` chooses) over Natural Earth land. The map alone, never the
  collections. Cards are drawn for each release beside it, never on request.
  404 for a taxon with no map to show, or whose card is not drawn yet for the
  map it has now. Species pages link it with `?v=`, the map's version, and
  that address is kept for good.
- **`GET /api/taxa/{name}/map.png`** gains `view`: `accessible` (the
  default, unchanged: the map within 500 km of the taxon's records) or `full`,
  a strong or weak map's full-extent view, to lay over the model's
  `full_map.bounds`; a weak map's is faint, as the weak map itself is.
  It carries the same colour scale beyond 500 km wherever conditions resemble
  the taxon's known sites and hatches the rest. It shows potential, not
  range: the model cannot tell ground nobody surveyed from ground searched
  without a find. 404 for a model without one (failed maps, and maps fitted
  before full views), and for every model until the site publishes full
  views; 400 for an unknown view. Added parameter.
- **`GET /api/taxa/{name}/ensemble.png`** gains `view`: `accessible` (the
  default, unchanged) or `full`, the combined map's full view, to lay over
  the ensemble's `full_map.bounds`. Inside the ground the combined map
  covers it is that map exactly; beyond it each model places a place on its
  own in-area scale, as its own full view does, with the combined map's
  weights, hatched where no model knows the conditions. Potential, not
  range. `layer=map` only (400 with `layer=disagreement`); 404 for a combined
  map without one and while the site does not publish full views; 400 for
  an unknown view. Added parameter.
- **`GET /api/taxa/{name}/ensemble`** gains `full_map` (`map`, `bounds`,
  `width`, `height`, `md5`, cell counts) when every model in the combined
  map has a full view, and each member may carry `full_md5`. Version the
  picture's URL with `v=<md5>`. Absent while the site does not publish full
  views. Added fields.
- **`GET /api/status`** gains `fullView`: whether this site publishes full
  views. Added field.
- **`GET /api/taxa/{name}/model`** gains `full_map` on strong and weak
  models: the full view's bounds, its cells and how many lie beyond reach. A
  weak model's has no `raster` or `dissimilarity`. Absent for failed models,
  for fits from before the 2026-10 rebuild, and while the site does not
  publish full views. Added field.
- **`GET /api/tracker`** is new: how the maps stood up to records validated
  after them. Each record first validated by DNA on a day is scored on the
  release that was live when the day began, at its own cell: its rank on the
  drawn map (0 to 1, so half land in the top half by chance), or counted
  apart when it falls outside the map's area of applicability or beyond its
  reach. Rows are split by grade, by new sites (over 5 km from every known
  record of the taxon) and by distance to the nearest known record, with an
  effort-corrected comparison (`beats_effort`, `boyce_effort`) against where
  every other taxon's finds landed. Releases from before the rebuild are kept
  apart (`scheme: "skill"`), and so are finds whose verdict came through the
  triage card, the priority list or automatic validation, each in a row of its
  own. Counts and shares only; shares are null below
  30 ranked places. `status: "not_started"` before the first run. New route.
- **`GET /api/tracker`**: `mean_rank_p` and `top_tenth_p` are never 0; a
  p-value below 1e-15 is given as 1e-15. The `band_500_plus` rows are
  described for what they are: finds beyond the maps' 500 km reach by
  construction, counted, not a test of the maps.
- **`GET /api/taxa/{name}`** gains `new_finds`: records validated since the
  map the taxon shows now was made, and how many fell in its top half;
  below 5 finds, only `finds_text: "fewer than 5"`. Absent when there are
  none. Added field.
- **The location prior gains trust signals** (`/api/prior`): each cell's
  `models` (how many strong models judge it) and `rank_sd` (how far apart
  their ranks are); each taxon's `map_strength`, weighted as the combined map
  weights its models; and two new files, `models.tsv` (each strong model's
  area-of-applicability threshold, map strength, AUC and weight) and `aoa.*`
  (each model's mean area-of-applicability index per 20 km cell). Added
  columns and files; nothing existing changes meaning.
- **`GET /api/taxa`** and **`/api/taxa/{name}`** gain `sites`: each taxon's
  5 km survey sites with a record, counted as the fits count them, for every
  taxon including those with no map yet. It shows how close a taxon is to a
  map's minimums (3 sites for a first map, 20 for the three full models). It
  is not part of the fingerprint, so it changes no model. Added field.
- **`GET /api/taxa/{name}`** gains `not_yet_validated`: how many of the
  taxon's sequenced records no validation project has given a verdict yet.
  The maps do not use them, and the count is not part of the taxon's
  fingerprint, so it changes no model. The field is absent until a pull has
  counted them, and 0 when there are none. Added field. Releases carry the
  counts as `public/unvalidated.tsv.gz`, the Zenodo archive as
  `taxa-not-yet-validated.tsv.gz`.
- **`GET /api/taxa/{name}/best-map`** is new: the one map to show for a
  taxon, for apps that show a single map per species. It is the combined map
  when two or more of the taxon's maps are strong, else its strong map with
  the best held-out skill, else nothing, with a reason (`too_few_sites`,
  `no_strong_model` or `not_modelled`). Always 200. It gives the overlay
  (versioned URL, bounds within -180..180, pixel size, opacity), the legend, a
  caption and the attribution. The shape is fixed by
  `inst/api/fixtures/best-map.json`.
- **`GET /api/maps/best`** is new: the same choice for every taxon that has
  one, in one list, with an ETag (304 on If-None-Match).
- **`GET /api/status`** gains `grading`: `"shift"` once maps are graded
  against shifted null models. Added field.

- **`GET /api/prior`** and **`GET /api/prior/{file}`** are new: the
  location prior, every strong map's ranks by 20 km cell over the whole of a
  taxon's reach (below the median included, unranked where the maps cannot
  judge the ground), with its taxa and the grid. For weighing a photo
  identification by where it was taken. Parquet and TSV; built when a release
  is finished, and in each Zenodo models version as `prior-*`.
- **`/api/here`** ranks each map inside its area of applicability, as its
  map is coloured: ground a map knows nothing about is no longer "here", and
  the ranks of the ground it does know are taken among that ground alone.

- **Model `grade`** on `/api/models`, `/api/taxa/{name}/model` and the
  release index: `strong` (passed its null test against shifted nulls),
  `weak` (not shown to beat clustered collecting), `failed` or `untested`.
  Decide whether to use a map on `grade == "strong"`, not on `skill`: a fit
  from before 2026-10-08 can have `skill: passed` against scattered nulls,
  which is `weak`. Added field. `null` gains `design`, `stopped_early` and
  `drawn`.

- **Stricter inputs.** Every `/api/` route refuses, with 400 and a JSON
  reason, a `grid` other than `draft` or `production`, and a `limit`,
  `offset`, `min_localities`, `lat`, `lng`, `min_score`, `nearby_km` or
  `width` that is not a finite number. These used to fail as 500s or be
  ignored. `/api/taxa` returns at most 1,000 rows a page: page with
  `offset` for more.
- **`GET /api/status`** gains `release`: the id, grid, creation time, code
  commit and the pull (time, records, taxa, fingerprint) of the release this
  server serves, beside the newest pull. Cite the release id. Added field.
- **`GET /api/taxa/{name}/ensemble`** and
  **`/ensemble.png?layer=map|disagreement`** are new: the average of a
  taxon's passing models, and where they disagree. A taxon with fewer than
  two passing models has none (404).
- Model metrics gain `map_strength` (0 for a weak or failed map,
  0.4 to 1 with its margin over the nulls), `applicability` (the area of
  applicability's threshold and the share of the accessible area inside it)
  and `record_years` (dated records, first, median and last year, share
  before 1991). Added fields.
- Every map image, ensemble image and GeoTIFF response carries
  `Link: <https://creativecommons.org/licenses/by-sa/4.0/>; rel="license"`.
- Errors are JSON everywhere, image routes included, and every answer from
  400 up is `no-store`. Public answers keep `Cache-Control: public` (five
  minutes; a minute for `/api/status`), except `/api/here`, which carries the
  visitor's point and is `private, no-store`.
- `/api/models` is rebuilt at most once a minute, so a model fitted moments
  ago can take up to a minute to appear.
- **`GET /api/names/{name}`** is new: the name Atlas uses now for a name
  you have. It answers with the name itself when it is current, the one
  current name it is another spelling of (punctuation and case only), or
  the name its records were renamed to on mycomap.org (`how`: `current`,
  `spelling` or `renamed`, with `via` listing earlier names). 404 when none
  applies. Releases carry `occurrences/renames.json`.
- **Renames come from mycomap.org's own record.** Each pull reads .org's
  name-change log, so `GET /api/names/{name}` follows every rename .org's
  Name Update makes, ahead of Atlas's guess from where the records went, and
  a name split on .org no longer looks like a dropped one. Rows in
  `occurrences/renames.json` gain `source` (`org` or `detected`) and, for
  `org`, `change`, the log's id, and `org_records_changed`, .org's count of
  every record it renamed (any status or place). `records` and `moved` count
  Atlas's own pull in both kinds of row. Added fields. A rename reaches the next pull
  and the next release; published releases never change.
- **Synonyms from mycomap.org are one taxon.** Each pull reads .org's synonym
  list and models records under an earlier name under the name .org files them
  under now, when that is one species-level taxon; splits stay as they are.
  On live data about 160 earlier names and 850 records fold, and about 110
  taxa that were modelled twice become one. Releases carry
  `occurrences/synonym-merges.json` (earlier name, current name, records, the
  list's sha256), `GET /api/names/{name}` follows an earlier name to its
  current one (`renames.json` rows with `source: "org-synonymy"`), and the
  pull summary gains `synonymy`. Added file and fields; taxon pages under an
  earlier name are retired with the next release.

### Maps

- **A name the kingdom lookup places outside fungi, less surely than an exact
  match, no longer holds back every map.** Its records are set aside for that
  night: the name gets no map and no count, and the other names update. Before,
  one such name (a code answered by a plant genus, or a species GBIF knows only
  by its genus) stopped the nightly until a person edited a list. A name set
  aside after it had a map loses that map the same night. If it is a fungus,
  adding it to the allow list brings it back with the next nightly, refitted.
  The night still stops when more than 25 names, more than 100 records, or more
  than 10 records of one name are set aside, as a broken lookup would look. The
  records waterfall's last step now shows both parts: named as a species of
  another kingdom, and set aside until a person checks the name.

- **Combined maps get a full view** (Steve, 2026-12-10), built when a
  release is finished, from its strong models' full views; a combined map
  whose models do not all have one yet gets none. The current release is
  finished again under this rule (finishing version 7), which refits
  nothing. Taxon pages offer "Everywhere conditions resemble its known
  sites" for the combined map too, and whenever a drawn map that did not
  fail is on the page; a map without a full view yet says so.
- **Maps are drawn in whole 50 km blocks.** A block is drawn only when its
  whole 50 km square, on one fixed grid shared by every map, lies inside the
  accessible area. Edges are stepped and pull in by up to about 70 km; the map
  inside them is unchanged. A map's raster is
  cropped to its blocks, so its `bounds` lie on block lines, and its counts by
  state (the model's `regions`, and the per-state answers built from them)
  count only the drawn cells: "within reach" means the kept blocks. Scores,
  null tests and grades are unchanged, and full views are not trimmed. The
  current release is finished again under the new rule (finishing version 6),
  which refits nothing: each map's area is built again from the records its
  job fitted it on and used only if it gives exactly the map as stored. A map
  whose area cannot be built again is taken off (`map: false` in the release's
  index) until it is fitted again, and the finished release counts these
  under `finished.not_drawn`. `finish-plan` says beforehand how many there
  will be.
- **Zenodo models versions carry an area-of-applicability mask, not the
  index.** Each model's `.aoa.tif` (and `.full.aoa.tif` for a full view) is
  1 where its conditions resemble its training sites, at or below the
  model's threshold, and 0 where they do not. The threshold is in each
  model's scores as `applicability.threshold`. The dissimilarity index
  itself (`.di.tif`, `.full.di.tif`) is kept with the release, for privacy,
  and no longer archived. Nothing on the site changes: maps are hatched from
  the same index as before. `release.json` says what was left out under
  `left_out`.
- **Weak maps get a full-extent view too.** Like a strong map's, it carries
  the colour scale beyond 500 km wherever conditions resemble the known
  sites, and is drawn faint, as the weak map itself is. It claims nothing:
  counts by state, the here index, combined maps, the prior and the sitemap
  read strong maps alone. It is the picture only: a weak map's full-view
  rasters are not kept or published, so its model's `full_map` has no
  `raster` or `dissimilarity`. Failed maps get none.

- **iNaturalist records placed to within 2 km are kept** (it was 1 km).
  Obscured records stay out as before. Each pull records its cutoff
  (`max_accuracy_m` in its summary); earlier pulls used 1 km.

- **Collection cells leave out Mushroom Observer records the source no longer
  holds.** A record .org marks as deleted at Mushroom Observer is kept in the
  pull when its answer was cached, and models still learn from it, but it is
  no longer counted in the published collection cells.

- **Records no longer lost to another source's number.** The pull left out
  any record whose number matched an iNaturalist observation that
  iNaturalist obscures or places coarsely, whatever its source: .org's
  sources number their records independently. Only iNaturalist records are
  checked now. On 2026-10-18 that brings 15 Mushroom Observer records into
  the pull, so the record-set fingerprint of the next pull moves and the
  taxa they belong to are refitted.

- **Full-extent maps.** Each strong map is also predicted over the whole of
  North America, beyond its 500 km reach, on the same colour scale, with
  ground the model knows nothing about hatched (most of the continent, far
  from its finds). The 500 km map stays the default, byte for byte as
  before; releases add `<taxon>.full.png`, `.full.tif` and `.full.di.tif`.
  Weak and failed maps are not projected.

- **A stricter null test.** Every map is tested against null species that
  keep its own clustering (its detections rotated and moved onto other
  survey sites), up to 99, stopping once 5 do as well. The old scattered
  nulls let clustered collecting alone pass. Expect far fewer maps to pass:
  on simulated species about a quarter of real habitat signals did. Only
  strong maps are used for Explore, state verdicts ("likely" and
  "possible"), combined maps and the sitemap; weak and failed maps are drawn
  faint on their taxon page, worded "skill on held-out ground, but not shown
  to beat clustered collecting" (weak) or "no better than chance on held-out
  ground" (failed). Every model is refitted.

- **Colour now follows skill and data.** Each map is ranked on the
  equal-area grid, only over its area of applicability (Meyer and Pebesma
  2021); ground with conditions no training site resembles is hatched grey
  and left out of the ranking. The overlay's opacity follows `map_strength`.
  A taxon with two or more passing models also gets a combined map and a
  layer showing where they disagree.
- **Every stored model is refitted** on the next full run: the design now
  records the area of applicability.
- **Fewer, better-placed records.** A Mushroom Observer record needs a
  visible GPS point, or a named location whose centre is within 5 km of all
  of it, and its coordinate now comes from Mushroom Observer's own answer:
  the GPS point, or else that location's centre. mycomap.org's copy often
  held the centre of a larger place, or a point outside the location. A
  hidden GPS point counts as none, so the location decides. A MyCoPortal record placed on a county's or state's centre is left
  out. Records with no cached answer yet are kept. Some taxa may drop below
  the sites a model needs.
- **Records are named by their DNA.** A record is modelled under the name of
  its approved sequences, not the name the record carries, which is often
  never updated after the sequence is named (a record still called
  *Tubaria* sp. 'IN01' whose sequences say *Tubaria hiemalis*). Records whose
  sequences name two species, or only a genus, are left out, and so are
  records with no approved named sequence mycomap.org can link to them (mostly
  Mushroom Observer, MyCoPortal and GenBank records, which come back as those
  links are built). A genus-only record whose sequences name a species now
  counts. On the 8 October 2026 pull this renamed 4,837 records, left out
  5,747, and changed the record set
  of 1,435 taxa with 10 or more localities: *Tubaria hiemalis* goes from 3 to
  125 localities, *Tubaria* sp. 'IN01' from 153 to 26.
- A sparse map that failed its null test no longer quotes a skill rate
  borrowed from thinned common fungi; it says there are too few sites to
  tell.
- Every taxon's maps carry a notice of what they are (suitable habitat, not
  presence or abundance; never for deciding what is safe to eat or for
  permits), a provisional-name warning where it applies, a citation with
  the release id and a Copy button, and the maps' licence: CC BY-SA 4.0,
  as they derive from WorldClim 2.1. The footer credits every source.
- Public pages say what is missing ("too few sites", "waits for the next
  rebuild") instead of naming a command to run.
- **Old links keep working.** A taxon page opened under a name Atlas no
  longer uses goes to the current name's page and says "Formerly …" or
  "… is another spelling of this name". Renames are found by comparing each
  full pull with the one before, by record id, from the next full pull on.

### Methods and studies (no change to production fits)

- **A pull by the rules the prospective read-out registered.**
  `pull-occurrences --rules=e3-registered` keeps the pull rules of
  2026-10-21 where the ordinary pull's have changed since (the 1 km
  iNaturalist cutoff, the species-level rule alone, no names joined by
  synonymy, no name left out by kingdom), in a data directory of its own. The read-out scores no other
  pull. Ordinary pulls are unchanged.
- **The prospective read-out checks the release it reads before it
  scores.** Its cached release.json and job record must be the store's, and
  every cached object the release lists, and its pull, must have the
  sha256 the release gives; any difference stops it with nothing scored.
  Its settings record the counts (`cache_check`). It also reports the drop
  list's removals split at the day the study was registered (2026-10-21):
  those by entries the list held then, by entries added after, and by
  undated entries (`exclusions_by_registration`), from the counts each pull
  now records by the day an entry was added (`removed_by_day_added`).

- `study-virtual`: virtual species with a known habitat, collected at the
  real survey sites with their real effort, to compare Maxent's effort
  handling, a detection model and the forest against the truth. Result:
  production Maxent, without an effort correction, stays.
- `study-blocks`: whether the cross-validation block size tests at the
  distances a map predicts at (kNNDM's question).
- Null models that keep a taxon's clustering (`shift`, `shift-effort`), a
  sequential early-stopping test and Benjamini-Hochberg q-values. Calibrated
  on 99 virtual species: scattered nulls passed 74% of species with no
  habitat signal, shifted ones 2%; production now uses shifted nulls (see
  Maps).
- Candidate layers, not yet in production: ClimateNA 1991-2020 normals (the
  test kept WorldClim), and host trees by species, one band for each of 316
  tree species beside the genera. Walnut, hackberry, bald cypress, redwoods
  and incense-cedar join the host genera, elm keeps a place where it is at
  least 1% of the trees, and all host layers show as "Host trees".
- The Methods page matches the code: the record rules, the number of
  predictors and models, the area of applicability, map strength, the
  combined map and the null test's limits.

### The site

- **A species' page links to its original description in MycoMap Library and to
  its DNA finds in DataMine**, when it has them. mycomap.org says which exist;
  the page does not wait for the answer, and the links use nothing of either
  site in the maps.
- **Shared links show Atlas's own card.** Facebook, X, iMessage, Slack and
  other apps used to show the MycoMap logo and one generic line for every
  page. Every page now shows a large card: the site's name, "habitat maps for
  North America's fungi" and a habitat map. A species page shows its own
  card: its name, its record count and its map, with a line saying the map
  shows suitable habitat, not sightings. A species with no map yet says why.
  Link-preview robots, and only them, get a species page's tags from the
  server. People and search engines get the same page as before.
- A running count on Home of how the maps stood up to records validated
  after they were made, linking to a new Methods section, "How the maps stood
  up", with the tables and the caveat that finds cluster where people already
  collect. A taxon page says how many new finds its map has had, and how many
  fell in its top half.
- Map backgrounds now come from Stadia Maps (the OSM Bright style, drawn from
  OpenStreetMap data) instead of OpenStreetMap's own tile servers, whose
  policy is for light use. The credits under every map, the footer, the
  Sources page and the privacy page say so.
- Taxon pages show "Sequenced but not yet validated: N" beside the validated
  count when a taxon has records waiting for review, with a short note that
  the maps do not use them yet.
- **How to read a map** (`/guide`), linked from every taxon page and the home
  page: what the colours, dots and hatching mean, strong and faint maps (with
  the notes faint maps carry), the combined map and where its models
  disagree, and what a map is not: suitable habitat, not a sighting, and not
  for foraging.
- The home page says in two sentences what Atlas is and how it differs, then
  offers four ways in: explore a species, what could grow near me, embed or
  download, and how it works. Its preview map is a strong map once the
  release has any.
- A featured-species slot on the home page, filled from `web/public/featured.json`
  (up to three names, each with an optional note). It stays hidden while the
  list is empty.
- On a phone, each map's full-screen button is a thumb-sized target, and the
  "expand across all three panels" button is hidden, since the panels stack
  full width there anyway.
- A privacy page (`/privacy`): no analytics, a cookie only on sign-in, what
  the web logs keep, and what Cloudflare and OpenStreetMap see.
- Fonts are served from the site instead of Google Fonts, and every map's
  background comes from `tile.openstreetmap.org` rather than its retired
  `{s}.` subdomains.
- Every page, taxon pages included, has its own title and description, with
  link-preview tags; `robots.txt` points to a sitemap; an embedded map
  (`/embed/taxa/...`) is marked `noindex`, and an unknown address is
  answered with the app's not-found page, a 404 and `noindex`.
- The Developers page says how stable the API is (this file's promise).
- The footer links to reporting a map problem on GitHub, and to the private
  route for a map that shows a collection site too precisely.

### The server

- `./atlas finish-current` finishes the current release on EC2 now, as the
  nightly would. The nightly, a job run on EC2 and `finish-current` hold the
  box's orchestrator lock, and one refuses to start while another holds it. A
  release finished under a later finishing rule counts as finished, and the
  paper's frozen release is never finished again (`ATLAS_FROZEN_RELEASES`).
- **A pull's QA is compared with the last pull that was let through**
  (`occurrences/qa-baseline.json`), not with the night before. A stop no
  longer clears itself the next night. It holds the site on its last release
  every night until the change goes away or someone accepts it with the new
  `./atlas accept-qa --accept-qa=<stamp>:<check>`, which plans nothing and
  makes that pull the baseline. Each report says what it was compared with
  (`compared_with`). The "sources" check counts MyCoPortal's two labels as one
  source, and stops only on a move of 50 records or more (was 20).
- A Zenodo draft now publishes itself 3 days after it is made
  (`ATLAS_ZENODO_PUBLISH_AFTER_DAYS`), unless a person deletes it on
  zenodo.org first: `atlas archive-auto-publish`, run daily by
  `atlas-zenodo-publish.timer`. It publishes only a draft that reads back as
  it was made (version label, title, description, file names and MD5s), and
  refuses while the version before it carries description text a person
  added on Zenodo. A deleted draft is marked discarded; one a person
  published there has its DOI recorded.
- A fit that fails at a step it names (cross-validation, tuning, the final
  fit, the null test, ...) is recorded privately against its record set and
  settings and not planned again until either changes; its kept model is
  marked `kept_after_failed_refit` in the release index, with the step. A
  failure no step names (a lost worker, memory) is tried again as before.
- A worker launch refused for the account's vCPU limit tries the listed
  instance types with fewer vCPUs before waiting for the next poll.
- A worker's log no longer records the session token it asks the instance
  metadata service with; it says its instance type instead.

- `atlas track-new-finds` scores records first validated since each map was
  made (lookups only: this machine's newest pull and the store; nothing is
  asked of mycomap.org). Its per-find ledger is private, kept under the
  store's `private/tracker/` prefix and never published; the summary it
  serves is counts and shares. A failed run only warns. It is meant to run
  daily after the nightly pull; it is not installed as a unit yet.
- `atlas sitemap` writes the site's pages and every taxon whose model passed
  its null test and drew a map. The nightly job puts it in the web root after
  `pull-release`, and a deploy keeps it.
- A failed nightly run, or an API that stops answering (checked every 5
  minutes), is recorded in the journal (`atlas-alert`), in
  `/srv/atlas/data/health` and in the login banner.
- nginx keeps the API's public answers for as long as their own headers
  allow, never for a token holder, sign-in or an error; requests for the
  same thing at once wait for one answer. deploy.sh does not install nginx
  files: the new site configuration is copied to the box by hand.
