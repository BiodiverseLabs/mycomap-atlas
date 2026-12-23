# Pre-registration: prospective tracking on the frozen release (paper E3)

- **Status.** **REGISTERED 2026-10-21**, before any outcome look: no test
  find has been counted or scored. Drafted by the paper lane, reviewed by
  the method lane (edits applied), approved by Steve with the read-out date
  2026-12-15 (relayed by the Atlas coordinator, 2026-10-21). Changes after
  registration go under "Deviations", dated, before the read-out.
- **Question.** Does a map's grade predict how it ranks records validated
  after the release was made, under the same rules as the hindcast (E2) and
  the distance baseline (E6b)? Serves C2. E2 tested the grade on a refit
  from older records; E3 tests the published maps themselves.
- **Reproducibility.** frozen (the published release; no refit).

## Why one read-out, and not daily scoring

The frozen release 20261013T191324Z-fa1b4198 has been the live release
since 2026-10-13 23:03 UTC, and with the nightly off no other release has
replaced it. Every record first validated after its pull
(occurrences-20261012T051017Z-x73b85b36) is therefore unseen by the maps,
whether it is scored the day it turns green or at a read-out months later.
So no prospective find is lost while the nightly is off. The test needs
this file registered before anyone looks, and one scoring run at the
read-out date. Every find first validated from 2026-10-14 is scored on
fa1b4198 whatever release is live by then, since any such find is unseen
by it; the nightly can resume without ending E3.

The old-grading backfill (`2026-10-18-tracker-backfill-old-grading.md`)
scored finds up to 2026-10-12 on older releases only; no find has been
scored on fa1b4198.

## Data

- **Maps.** Release fa1b4198, as published: grades, area of applicability,
  500 km reach.
- **Test finds.** Records eligible under the read-out pull's rules at a named
  commit, read from a fresh pull at the read-out, whose first validation date
  (`first_green_on`) is on or after **2026-10-14** (the first full day the
  release was live) and on or before the read-out date, and whose record
  id is not in the frozen pull. Finds first validated on 2026-10-12 or
  2026-10-13 (after the pull, before the release was live) are reported
  apart.
  - **Pull rules at the read-out.** As on Atlas main 0bdb934: first
    validation keyed by source (8edc15d); name changes (ee9f3fe); sequence
    flags (9379a64 contaminant, 06cf6ea wrong observation or specimen,
    31709fa ONT Trashcan reads), under which a flagged sequence never names
    a record, so the record keeps its other clean sequences' name, or its
    record name if none is left; the drop list (643b444); and the Mushroom
    Observer rules as there (the location box, and records deleted at the
    source with no cached answer dropped). The frozen 2026-10-12 pull
    predates the three sequence flags. The read-out applies the operations
    box's drop list (copied in if the read-out pull runs in its own data
    directory), and records its hash and removed count. The frozen pull's
    exclusion list of 76 erroneous records still applies. The read-out runs
    at a later commit that adds only the study-score mode, named at the
    read-out; any other change to the pull rules before then is a dated
    deviation. Each rule's count of removed or renamed finds is reported.
  - **Leak paths and their guards.** A record in the frozen pull: excluded
    by its id. A first-validation date moved across the cutoff by a
    cross-source collision: prevented by 8edc15d, and caught by the id rule
    in any case. A record green before the pull but missing from it:
    excluded by the date rule. A cross-post twin of a training record (the
    same find posted to two sources): cannot be detected for these records
    (the twin lists come from MycoMap Vision's v1 photo hashes, which hold
    no record validated after 2026-10-14), so it is a stated limitation; a
    near twin falls among known places, and E2 did not exclude twins
    either.
- **Unit.** A place: one taxon in one 5 km cell, as E2.
- **Matching.** A find counts for a taxon by the name the frozen release
  uses for it. Renames and respellings logged after the find's first
  validation (mycomap.org's dated, record-level name-change log, read by
  every pull into `occurrences/name-changes.json`, Atlas ee9f3fe) are
  mapped back to the release's name. Merges and splits, which have no
  unique inverse, and names that no log entry maps, are kept apart and
  counted. A find whose identity has no model in the release, including
  one renamed or re-identified into such a taxon, is kept apart and
  counted as "no model", by kind of change.
- **Kept apart, with counts:** as E2 (taxa with no model, unknown names,
  beyond reach, outside the area of applicability); merges, splits and
  unmapped names; and finds whose record id is in the frozen pull.

- **Privacy.** Scoring runs in Atlas's private compute, where exact
  coordinates stay. Anything published from E3 (the registry entry, the
  paper, supplements, the site) gives aggregate numbers only: no record
  ids, coordinates or cell ids, and no per-find listing. Records whose
  location the source hides, obscures or may hide are scored like any
  other but are never listed or drawn, as in every published layer.

## Scores and baselines

As E2: rank within each model's area of applicability, top half, top
tenth, mean rank, Boyce (reported, not tested), and beats-effort against
the cells of other taxa's finds in the same period. The distance kernel is
built as in E6b, from each taxon's training survey sites in the frozen
pull, with the bandwidth chosen on its production folds and re-ranked over
each model's area of applicability, so that every model place has a kernel
place.

## Hypotheses (bootstrap over taxa, 10,000 resamples, seed 1; 95% percentile intervals)

- **H3a.** Strong maps: top-half share, lower bound > 0.5.
- **H3b.** Strong minus failed: top-half share, lower bound > 0.
- **H3c.** Strong minus the distance kernel on the same places: top-half
  share, lower bound > 0. (In E6b this was the registered test; here it is
  registered for the published maps.)
- **Reported, not tested:** beats-effort, top tenth and mean rank by grade;
  weak, moderate and indicative against the kernel; new (> 5 km) and known
  places; distance bands 5–25, 25–100, 100–500 km; inside and outside the
  area of applicability; combined maps.
- **Too few finds.** A grade with fewer than 30 ranked places is reported
  as untested (E2's rule). If strong maps have fewer than 30 ranked places
  at the read-out, H3a–H3c are reported as untested and descriptive only.

## Read-out

- **Date.** **2026-12-15** (Steve): test finds are those first validated
  from 2026-10-14 to 2026-12-15 inclusive, and the scoring run follows
  (about 2026-12-16). One read-out; no interim look at outcomes. The only
  interim look allowed is `--counts-only`: the count of finds by grade (no
  ranks), to judge whether H3a–H3c will have 30 places.
- **Recorded at the read-out:** the read-out pull's commit and id, and the
  name-change log's cursor (the last change it holds).
- **What the result does to C2.** H3a–H3c hold: the published maps behave
  as the hindcast's did, and C2 cites both. H3c fails with H3a and H3b
  holding: C2 states that the published strong maps beat chance and failed
  maps on later finds, but not distance, and the Discussion weighs this
  against E6b. H3a or H3b fails: C2 is narrowed to the hindcast and the
  difference is discussed.

## Expected sample (from registered data only)

No post-pull find has been counted for this estimate. E2's test window
(first validated 2026-08-18 to the pull on 2026-10-12, about 1.8 months)
gave 8,280 records and 7,509 places, of which strong maps ranked 486
places of 214 taxa: about 4,000 places and 260 strong-map places a month.
The old-grading backfill gave 1,464 finds in the 10 days to 2026-10-12, a
similar pace. The frozen release has more strong taxa (470) than the
hindcast (414). So about two months of finds (to mid-December) should give
roughly 500 strong-map places, the size at which H6b's interval cleared
zero in E6b (486 places, lower bound 0.015). One month would likely leave
H3c's interval spanning zero for an effect of E6b's size. [Estimate only;
the pace of validation varies.]

## Cost

- **Code.** A small study-score mode, built and reviewed before the
  read-out (about 1–2 days with tests, after Steve's approval): a published
  release, a local fresh pull, first validation on or after a date, record
  id not in the release's pull, and a counts-only switch. Today study-score
  accepts only a private hindcast.
- **Kernels.** study-distance on fa1b4198, about E6b's size: 3 × 8xlarge
  for about 1–1.5 h, about USD 3–5 on spot (Implementation, above).
- **Read-out.** A fresh pull made on the operations box (in a separate
  data directory, so the live site keeps its pull) and staged to a private
  store prefix, then scored on one small EC2 worker (about USD 0.30), since
  E2's scoring did not fit the box's memory cap.

## Implementation (not a design change)

Recorded 2026-10-21, after registration and before any outcome look, from
the method lane's read-out mode (Atlas study/e3-readout 44d007a, one
commit on 674c5e4, built against this file at 77a2520, awaiting Steve's
review). 44d007a adds the pull's naming audit to the results file (how the
pull named its records, including the sequences its flags set aside),
beside the drop list's and the Mushroom Observer counts. H3a, H3b and H3c
are wired as E2's H2a and H2b and E6b's H6b on these finds, unchanged;
`--counts-only` writes no rank, share or score, and a test checks that.

- **Record id rule.** "Not in the frozen pull" is checked by source key
  and by mycomap.org row id, and a find matching either is excluded: a
  stricter reading that also catches a record re-keyed between pulls.
- **Names.** A find counts under its name on its first-validation day.
  Renames and respellings logged after that day are undone, a chain back
  to the first change's old name. Merges and splits are kept apart.
- **Kept-apart categories**, as the results file names them:
  in_release_pull, undated, green_before_pull, before_live (the finds of
  2026-10-12 and 10-13), after_until, name_merge, name_split,
  name_same_day, off_grid; then the scorer's own classes (no model,
  unknown name, outside the area of applicability, beyond reach). The
  counts of names undone, by rename and respelling, are reported.
- **The distance kernels (written 2026-10-21, before they run).** Steve
  moved them from November to as soon as an image builds.
  `study-distance` on release 20261013T191324Z-fa1b4198 (Atlas main at a
  commit holding the E6b fixes and e3-readout 44d007a), 3 shards of 30
  workers, every shard on r7i.8xlarge (Intel): one processor family,
  unlike E6b's first run, whose mixed r7i and r7a shards caused its 35
  refusals (E6b prereg, Deviations, 2026-10-20). Each kernel's folds are
  checked against the release's recorded model, as in E6b. A taxon refused
  as a mismatch on r7i is rebuilt on r7a (AMD) in one patch job
  (`study-distance --taxa`), and study-score reads both
  (`--kernels-from=MAIN,PATCH`); fa1b4198 records no per-model machine, so
  this is how the family that fitted each model is found. E6b's patch
  matched all 35 on r7a, so a taxon matching on neither family is expected
  rarely if at all; such a taxon keeps no kernel, is left out of H3c and
  the other kernel comparisons, and is counted by its reason. The kernels
  depend only on the frozen pull: their results files hold per-taxon
  kernel rows (bandwidth, AUC on the training folds) and never a test
  find, so they are built before the read-out with no look at any test
  find. Cost about USD 3–5 on spot, plus cents for the patch.

## Runs

Logged as the operations lane reports them; numbers only. No test find is
read by any of these jobs.

- **Kernels, main (launched 2026-10-21 about 05:26 UTC).**
  study-20261021T052559Z-eff180db, image 7915ff8 (Atlas main with
  e3-readout 44d007a and the E12 block step b407054), `study-distance
  --release=20261013T191324Z-fa1b4198`, 3 × r7i.8xlarge, 30 workers each;
  Steve confirmed it directly with the operations lane. The r7a patch for
  any mismatch follows.
  - **Result (2026-10-21).** All 3 shards on r7i.8xlarge (Intel Xeon
    Platinum 8488C), 05:28 to 07:08 UTC. 6,369 modelled taxa: 5,679 scored
    (5,679 kernels), 690 refused as "mismatch", 0 refused otherwise, 0
    failed. Of the 690: 649 differ in folds only, 26 in block and folds, 15
    in block only.
  - Every taxon's record set and detection sites, rebuilt from the release's
    pull, equal its model's recorded fingerprint and presences: 0 of 6,369
    differ in either (the check tests both for every taxon, scored or
    refused). The differences are in folds and blocks only (Deviations,
    2026-10-21).
- **Kernels, patch 1 (launched 2026-10-21 14:27 UTC).**
  study-20261021T142054Z-a972d74e, image c56d2dc (Atlas main with
  fix/distance-pull-from 714c35f), `study-distance
  --release=20261013T191324Z-fa1b4198 --pull-from=20261013T022520Z-2cb67f32
  --workers=8 --taxa=<the 690 refused>` (the stored list's sha256
  de79392e…, equal to the file's), one r7i.4xlarge (spot): the 690 rebuilt
  from R_main's pull, the one most of the release's models were fitted on.
  Steve confirmed it directly with the operations lane.
  - It left no result: its spot worker was reclaimed four times, the last
    at 17:10 UTC with 648 of the 690 done, and a study shard keeps nothing
    until it reports. Nothing from it is used.
  - **Rerun:** study-20261021T185333Z-a972d74e, the same image, arguments
    and taxa list, on one r7i.4xlarge on-demand (Steve), launched 18:53 UTC.
  - **Result (2026-10-21).** r7i.4xlarge (Intel Xeon Platinum 8488C),
    18:56 to 19:11 UTC, rebuilt from R_main's pull: 681 of the 690 scored
    (681 kernels), 9 mismatch, 0 refused otherwise, 0 failed. All 9 are
    full-design taxa (20 to 36 sites) checked against a Maxent model R_main
    fitted, and all differ in block (5 also in folds): the processor-family
    variogram effect E6b and E12 found. R_main ran on a mix of instance
    families (Intel and AMD, two generations each) and recorded no machine
    per model, so the 9 are rebuilt on the AMD family next.
- **Kernels, patch 2 (launched 2026-10-25 14:56 UTC).**
  study-20261025T145556Z-26f877fe, image c56d2dc, the same arguments as
  patch 1 with `--workers=3 --taxa=<the 9 refused>` (sha256 a1aa21c0…, equal
  on the PC and the box), one r7a.xlarge (spot). Steve confirmed it directly
  with the operations lane.
  - **Result (2026-10-25).** r7a.xlarge (AMD EPYC 9R14, Zen 4), 14:57 to
    15:00 UTC, rebuilt from R_main's pull: 9 of 9 scored (9 kernels), 0
    mismatch, 0 refused otherwise, 0 failed. These 9 models were fitted on
    Zen 4. No further patch is needed.
- **Kernel set for the read-out.** 6,369 of 6,369 modelled taxa in fa1b4198
  have a kernel: 5,679 from the main job, 681 from patch 1's rerun, 9 from
  patch 2. None is left without one. study-score reads
  `--kernels-from=20261021T052559Z-eff180db,20261021T185333Z-a972d74e,20261025T145556Z-26f877fe`.
- **Read-out, first attempt (launched 2026-12-22 06:22:08 UTC): no
  result.** Unlike the jobs above, this one reads the test finds.
  study-20261222T062151Z-90b1825a, image
  ghcr.io/biodiverselabs/mycomap-atlas:8a1e12766555da207dc463c21b15ffc6f6ad686a
  (Atlas main 8a1e127), digest
  sha256:e0f046b5f3db60b7b1dc01ae96d4563d314d4282757127d215633653b310eeb7
  (the operations box's copy; the worker pulled the same tag, and its digest
  was not recorded separately), `plan-study --command=study-score --shards=1
  --args="--release=20261013T191324Z-fa1b4198
  --finds-pull=private/study/e3-pull-20261222/ --from=2026-10-14
  --until=2026-12-15
  --kernels-from=study-20261021T052559Z-eff180db,study-20261021T185333Z-a972d74e,study-20261025T145556Z-26f877fe"`,
  then `run-job-ec2 --job=study-20261222T062151Z-90b1825a`, on the read-out
  pull 20261222T061422Z (157,427 records, made under
  --rules=e3-registered), one r7i.2xlarge on demand. The orchestrator
  reported the 2-hour deadline passed at 08:22:55 UTC with the one shard
  unreported. The worker's last monitoring data is from 08:23 UTC, and no
  call to terminate it is recorded. The worker's CPU and network record
  shows it downloading for about 70 minutes and then computing on one core
  for its last 35 minutes of readings, to 08:20 UTC. It wrote no results;
  its job record and a worker log (23 stored versions, one per 5-minute
  upload, the last at 08:18:46 UTC) are all that exist. As of 18:07 UTC on
  2026-12-23 no one has read any version of the log. Programs run that day
  on the last version only returned its sha256
  (f7246aa2f75f77773314ab9e9bf03d03d5d9121c26e494e476cdc4bf36b0dc18), its
  byte count (15,367), that its MD5 equals the ETag the store holds, and
  three line counts: lines beginning "+ docker run", 1; lines after that not
  beginning "+", 0; lines beginning "+ STATUS=", which the worker writes
  when the scoring command ends, 0. No line, word or number written in the
  log was printed, and the programs kept no copy of it. As of 18:07 UTC on
  2026-12-23 no count, rank, share or score has been seen by any lane.
  Nothing from this attempt is used.
  - **The staged pull.** Three files under
    private/study/e3-pull-20261222/, staged 2026-12-22 06:21:39 UTC, before
    the job was planned. Their sha256, taken on 2026-12-23 from the
    operations box's copies:
    occurrences-20261222T061422Z.tsv.gz
    1f851888f477210e72208db9e2414d3863b7cf66fc2ef96dfb293c851f893b56,
    latest.json
    333f6ca1897c8acc7e54a84bb3d137babef0e539f97dec654981d3030e381373,
    name-changes.json
    673133d1cdbaa6c17473d88cb719776e78399bcb7e314040b1ab807ed90077b0. Each
    stored object matches its box copy by MD5 and size, and has one version,
    dated at staging.
  - **Second attempt.** The same staged pull, image and arguments, as a new
    job on one r7i.2xlarge on demand, with a deadline of 12 hours and no
    automatic replacement of a lost worker. The first run that writes
    results is the read-out.

## Deviations

- **2026-10-21, after registration and before any outcome look: same-day
  name changes kept apart.** A rename or respelling logged on the find's
  first-validation day itself is kept apart (name_same_day), because the
  log's time cannot say whether the change came before or after the
  validation. This adds one kept-apart class; the hypotheses, the test
  set's dates and the scores are unchanged.
- **2026-10-21, before any outcome look: rule counts at the pull level.**
  The registered text says each rule's count of removed or renamed finds
  is reported. The pull does not trace these among test finds alone (a
  removed row is not in it, and a record renamed by a sequence flag
  carries only its final name), so each rule's count is reported as the
  pull records it, over all its records: the drop list's removed rows,
  the Mushroom Observer rules' counts, and the naming audit. Counts among
  the test finds alone would need a change to the pull, which is not
  planned. The test set,
  hypotheses and scores are unchanged.
- **2026-10-21, before the read-out and before any patch: the kernels are
  rebuilt from the pull each model was fitted on, not the release's own.**
  The main kernel run (study-20261021T052559Z-eff180db) scored 5,679 taxa
  and refused 690 as "mismatch": 649 with the same records, seed and block
  but other folds, 26 with another block and other folds, 15 with another
  block only. None differed in records, presences, design or seed. No test
  find was read.
  - **Cause.** Three pulls stand behind fa1b4198. Its manifest names the
    retirement job's pull, occurrences-20261012T051017Z-x73b85b36: the
    2026-10-12 pull less 76 rows the drop list removed on 2026-10-13 (22
    bogus iNaturalist links at 06:15 UTC, then 54 non-fungal sequence names
    at 13:34). Most of its models were fitted on the pull before either drop:
    R_main (9,534 tasks) and the full-view refresh (576 models, which still
    used the original pull). The targeted job's 7 models used the pull with
    only the first 22 rows dropped. A taxon's background sample is drawn from
    other taxa's records nearby, so a training table rebuilt from the
    release's pull differs, and its folds with it, wherever one of the 76
    rows lay within reach, though the taxon's own records do not. E6b did
    not meet this: the hindcast was fitted on the pull it names. E12 did not
    either: its refits use each model's fitting job's inputs.
  - **Handling.**
    - The 690 are rebuilt with `study-distance --pull-from=<job>` (Atlas
      fix/distance-pull-from 714c35f, reviewed before it runs), first from
      R_main's job on r7i.
    - Any still refused are rebuilt from the targeted job's pull, or on r7a
      for a block that differs by processor family (the registered patch).
    - Every rebuild keeps the same strict check against the release's
      recorded folds, and study-score reads every job
      (`--kernels-from=MAIN,PATCH,...`).
    - A taxon that still matches no pull and no family keeps no kernel and is
      counted, as registered.
  - **Unchanged.** The design, the hypotheses, the test finds and the scorer.
    The test finds' training set and known places stay the release's pull,
    which lacks only the 76 erroneous rows.
- **2026-11-24, before the read-out and before any outcome look: "as
  published" means the release as built.** A clarification, not a change.
  - **What it clarifies.** Data says "Maps. Release fa1b4198, as published:
    grades, area of applicability, 500 km reach." A later deposit of this
    release's files may hold map files that differ from the release's own,
    for privacy. E3 reads release 20261013T191324Z-fa1b4198's own maps as
    stored: the files whose checksums its release.json holds. It reads no
    deposit copy made after the release. "As published" in Data therefore
    means the release as built.
  - **How the registered code reads them.** release.json lists every file
    the release publishes with its sha256, every map E3 reads among them.
    The read-out code (study/e3-readout 44d007a) looks up each map's sha256
    in that list, fetches the stored object by that hash, and refuses it if
    the download does not hash to it (R/tracker.R:239-252 at 44d007a).
  - **Unchanged.** The maps, grades, area of applicability and 500 km reach
    that E3 scores are the ones it was registered on. The design, the
    hypotheses, the test finds, the kernels, how finds are scored and the
    read-out date are unchanged. This adds to the entry and changes nothing
    in it.
  - **When, and by whom.** Written by the paper lane at 2026-11-24 01:49
    UTC, before the read-out. No E3 outcome had been looked at: no read-out
    and no counts-only look has been run, and no rank, share or score of any
    test find has been seen (the paper lane; the operations lane, from its
    run log; the method lane). What has run for E3 are the distance-kernel
    jobs under Runs, which build each taxon's kernel and check it against
    the release's folds and blocks; they read no test find. The read-out
    code was deployed with the main kernel job's image on 2026-10-21 and has
    not been run.
  - **A check to be added before the read-out.** One gap remains: a map
    already in the read-out machine's local cache is reused without being
    hashed again. Before the read-out, the scorer will hash each cached
    object it is about to read against release.json, stop on any
    difference, and record the number of files checked in the results'
    settings. It goes in the scorer, not in the shared tracker code, and
    does not touch the scorer's arithmetic, the kernels, the test finds or
    the pull rules. Because it changes read-out code after registration, it
    gets its own dated Implementation note before the read-out.
- **Implementation note, 2026-12-22, before the read-out pull and before any
  outcome look: the read-out pull keeps the registered pull rules, and the
  read-out checks what it reads.** Code changed after registration; what E3
  measures is unchanged.
  - **Pull rules changed on Atlas main since 0bdb934, and what E3 does.** The
    entry fixes the pull rules "as on Atlas main 0bdb934" and makes any other
    change a dated deviation. Four changes to which records a pull keeps, or
    how it names them, were made afterwards for the maps, with no E3 outcome
    seen:
    - b846508 (2026-11-05): sections, rank words and names that are no taxon
      leave the pull;
    - 88d7d67 (2026-11-05): names GBIF matches exactly in another kingdom
      leave the pull;
    - 0206f7e (2026-11-19): an iNaturalist record is kept when placed to
      within 2 km, no longer 1 km;
    - 612ae3d (2026-12-09): a record under an earlier name is filed under the
      name MycoMap uses now.
    The read-out pull is made by the registered rules instead
    (`pull-occurrences --rules=e3-registered`): the 1 km cutoff, the
    species-level rule as it was, no name joined to another, and no name left
    out by kingdom. Its manifest records them, and the read-out refuses a pull
    that does not. The join is skipped when the pull is made, not only undone
    when it is read, because the ordinary pull leaves out other kingdoms' names
    after joining: a record can leave under the name it was joined to, and
    reading the pull without its joins cannot bring it back. The read-out can
    still undo joins (`atlas_e3_unfold`) and records how many it undid
    (`synonymy_undone`); since the pull makes none, it is expected to read 0
    records joined and 0 finds renamed.
  - **How that was checked, and what the check covered.** Every package
    function the pull reaches was compared between 0bdb934 and the merged
    commit, and every commit since 0bdb934 that touches the pull's code was
    read: the drop-list keys (68d8ad6, b0154b2), the QA report and its stops,
    the not-yet-validated counts, the kingdom lookup, the hidden-place list
    (497810c, cb0bfff, and 8f9065c with its exact revert e708ae2), the
    record-by-record waterfall, and the names query, rewritten for speed in
    82b5865 (2026-10-29, after 0bdb934). None of them changes which records a
    pull by these rules keeps or how it names them: they count, report or
    stop without removing rows, are not run by such a pull, or, for the names
    query, name exactly the same records by that commit's own tests against
    Postgres. On made-up records, the registered commit's own code and the
    merged code gave the same pull file, byte for byte, from the same record
    query. The Mushroom Observer rules (a record placed by its point, or by
    the centre of a location box whose half-diagonal is at most 5 km, and one
    with no cached answer left out) sit in that query and in mycomap.org's view atlas.mo_points, whose
    live definition was read on 2026-12-22 and is the one last changed on
    2026-10-12. The drop list is applied by the same rule; its content is the
    box's own list, as the entry says (see below). What this cannot cover is
    mycomap.org's data itself, which a pull reads as it finds it.
  - **What has and has not been run.** The pull by these rules, the refusals
    and the checks above have been run on made-up records only. The read-out
    pull is the first run against mycomap.org.
  - **The scoring date.** The entry gives the scoring run as about
    2026-12-16. The read-out pull is made after this note is registered, and
    scored after it; its date and time are those in the pull's manifest
    (`pulled_at`), which the read-out's results carry. The delay came from
    finding the pull-rule changes above and waiting for Steve's go, not from
    any E3 outcome. The window is unchanged: a record is a test find when its
    first validation, as the pull reads it, falls from 2026-10-14 to
    2026-12-15 and it is not in the release's own pull. The pull reads each
    record as it stands on the day it is made, so a record validated in the
    window but since un-validated, removed from mycomap.org, or placed less
    exactly than the rules allow is not in it and is not a find. A rename or respelling that
    .org's name-change log dates after a find's first validation is undone, as
    registered; a merge, a split, or a change logged on the validation day
    itself keeps the find apart, and each find kept apart is counted by why.
  - **The cache check promised on 2026-11-24.** Before it scores anything, the
    read-out fetches release.json and the job record from the store again and
    compares their sha256 with the cached copies, and checks that every cached
    object the release lists, and the release's pull, hashes to the sha256 the
    release gives. Any difference stops it with nothing scored. An object not
    yet cached is checked when fetched, as before. The settings record the
    number checked (`cache_check`). The check is in the scorer (R/studye3.R,
    `atlas_e3_check_cache`), not in the shared tracker code.
  - **The drop list's entries added after registration.** The list grew by six
    entries on 2026-11-14 for a plant exclusion decided on other grounds, with
    no E3 outcome seen; the read-out reports their removals separately. Every
    pull now records its drop-list removals by the day each entry was added: a
    change to what every pull records, not to which rows it keeps. The
    read-out gives, beside the list's hash and total, the rows removed by
    entries the list held on 2026-10-21, by entries added after that day, and
    by undated entries (expected 0), and stops if they do not add up to the
    total (`exclusions_by_registration`).
  - **The name-change log.** The read-out refuses a pull whose name-change log
    is missing or was not read to its end. Before, it would have scored finds
    under today's names without saying so.
  - **The read-out commit.** The entry says the read-out runs at a commit that
    adds only the study-score mode. It carries more: the changes above, and
    study-score's later additions for E2, E6a and E9. One of those writes an
    `exploratory` part into the results (the hypotheses by number of sites,
    and each model's null-test z). The entry did not register it; it is
    exploratory and does not enter H3a, H3b or H3c, which are computed as
    registered: on a made-up fixture the registered read-out code (44d007a)
    and the merged code gave the same finds, places and estimates for all
    three.
  - **The kernel jobs' ids.** The command under Runs lists them without their
    `study-` prefix; the read-out is run with the full ids
    (study-20261021T052559Z-eff180db, study-20261021T185333Z-a972d74e,
    study-20261025T145556Z-26f877fe). The jobs are the same three.
  - **Unchanged.** The design, the hypotheses, the maps and their grades, the
    test finds and how they are chosen, the kernels, and the window, 2026-10-14
    to 2026-12-15.
  - **A correction.** An earlier draft of this note (2026-12-11, never
    registered) said the pull rules E3 reads under were the registered ones
    once the synonymy join was undone. That was wrong: the other three changes
    had been missed. They were found on 2026-12-16 by comparing the pull code
    with 0bdb934, before any read-out pull was made.
  - **When, and by whom.** The code is mycomap-atlas commits b0154b2,
    4b56c5c, 0c19c7e, bc2e34b and 8a1e127, on Atlas main since a fast-forward
    to 8a1e12766555da207dc463c21b15ffc6f6ad686a at 02:49:50 UTC 2026-12-22,
    with Steve's OK. No E3 outcome had been looked at.
    - The method lane, as of 03:02 UTC 2026-12-22: it has run no E3 read-out,
      no counts-only look and no pull for the read-out, has seen no count,
      rank, share or score of any E3 test find, and built and tested these
      changes on made-up records only.
    - The operations lane, from its run log, as of 02:50 UTC 2026-12-22: it has run no E3 read-out and no counts-only look, has made no pull for the read-out, and has seen no count, rank, share or score of any E3 test find. What it has run for E3 are the distance-kernel jobs of 21 and 25 October (study-20261021T052559Z-eff180db, study-20261021T185333Z-a972d74e, study-20261025T145556Z-26f877fe, and the lost attempt study-20261021T142054Z-a972d74e), from which it saw how many kernels were built and which did not match the release's folds and blocks; since 25 November, code review and test runs of feat/e3-readout-checks on fixtures; and, on Steve's word on 22 December, the fast-forward of Atlas main to 8a1e12766555da207dc463c21b15ffc6f6ad686a at 02:49:50 UTC.
    - The paper lane, from its decision log, as of 02:51 UTC 2026-12-22: it has run no E3 read-out, no counts-only look and no pull for the read-out, has been sent none, and has seen no count, rank, share or score of any E3 test find. Its work on E3 has been the entry's text: the registration, the dated notes, the kernel jobs' counts as logged under Runs, and drafts of this note.
