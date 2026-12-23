# MycoMap Atlas: Habitat-suitability maps with a null-tested trust grade for DNA-defined North American macrofungi

*Title chosen by Steve, 2026-11-05 (112 characters; the journal allows 120,
sentence case, one colon, no uncommon acronyms). Living draft, version 0.9 (2026-10-13). Skeleton: headings, the
claims, the figures and tables each claim needs, and what is pending.
Methods prose is drafted from the public Methods page; Results wait for the
frozen release.*

| | |
|---|---|
| Author | Russell, Stephen D. (sole and corresponding author, as on the Zenodo records) |
| Target venue | **Ecological Monographs, Method** (Steve, 2026-10-13, "for now"); fallback MEE + a data descriptor (Appendix B) |
| Paper type | One combined methods and data paper (Steve, 2026-10-13) |
| Frozen release | **20261013T191324Z-fa1b4198** (finished 2026-10-13 19:13 UTC, 38,216 files): the finished (v5) release of the full-view refresh of the twice-cleaned October 2026 rebuild. Pull occurrences-20261012T051017Z-x73b85b36 (sha256 7d3c5d70…), 133,235 records / 16,252 taxa: the published records and taxa, after the 76-record exclusion list. Most models were fitted on the same 2026-10-12 pull before that list (R_main and the full-view refresh; the targeted job's 7 models on it less 22 rows), so the 76 records sit in other taxa's backgrounds but trained no published model as a presence (S2.4, S10). Lineage in section 3.3. Zenodo: layers doi:10.5281/zenodo.23463069; models doi:10.5281/zenodo.23463939 (19 October 2026; current version doi:10.5281/zenodo.24214060, 14 November 2026). [PENDING: code commit DOI] |
| Code | github.com/BiodiverseLabs/mycomap-atlas, GPL-3.0-or-later |
| Maps | atlas.mycomap.org, CC BY-SA 4.0 |

---

## Submission format (Ecological Monographs, guidelines revised September 2026)

Read on the journal's author guidelines and ESA's Open Research Policy pages,
2026-10-13.

- **Type and length.** Method: "new technological or analytical
  developments or compare existing methods while providing guidance and
  recommendations for best practices". At least 40 manuscript pages, no
  maximum, counting title page, text, references, tables, captions and
  figures but not supporting information. A presubmission inquiry is
  encouraged: ≤ 300 words, 5–10 references, optionally 1–2 figures, naming
  the type (draft: `presubmission-inquiry.md`).
- **Title page.** Journal, type, title (≤ 120 characters, sentence case, one
  colon at most, no uncommon acronyms), author with affiliation or
  "Independent Researcher, city, state, country", one corresponding email,
  the **Open Research statement**, and 6–12 key words in alphabetical order
  separated by semicolons.
- **Order.** Abstract (≤ 350 words, new page, no citations or URLs) → text →
  Acknowledgments (one paragraph) → Author Contributions → Conflict of
  Interest statement (required) → References (Wiley's Chicago author-date
  style; permanently archived sources only) → tables (each on its own page,
  one-sentence caption, no colour or shading) → figure captions together →
  figures (one per page; colourblind-safe; maps with latitude and longitude,
  north arrow, scale bar and border; 300–600 dpi; text 6–10 pt at 8.5 or
  18 cm width).
- **Layout.** Word (or LaTeX with a PDF), 12-pt Times New Roman,
  double-spaced, continuous line numbers, numbered pages, Letter, 1-inch
  margins, left-aligned. SI units.
- **Supporting information.** Appendices as PDFs named Appendix S1, S2…;
  a single appendix with sections is preferred; each carries its own
  references; items labelled "Appendix S1: Figure S1". Spreadsheets and
  large tables cannot be supporting information; they go to a repository.
- **Open Research (ESA policy).** Novel code must be reachable by reviewers
  at submission (public GitHub is acceptable) and archived with a Zenodo DOI
  at acceptance. Data are strongly encouraged at submission and required in
  a permanent public repository at acceptance, complete enough to replicate
  every table, figure and analysis; no embargo; "available from the author"
  is not allowed. Data from public databases need query details. Repository
  packages must not be named "Appendix S#".
- **AI.** Disclose which tool and how in the section the use concerns, again
  in the Acknowledgments, and on the submission form. AI cannot be an author.
- **Review and preprints.** Usually two anonymous reviewers; author names are
  not hidden. A preprint may be only the version as first submitted,
  declared in the "Dual Publication" field.
- **Cost.** $75 per typeset page on the subscription route (ESA members can
  get grants for up to 21 pages a year in this journal); open access is
  optional at Wiley's price (not confirmed).

---

## Core claims

The paper makes four claims and asks one pre-declared question. Every figure
and table below serves one of them. (Plan revised 2026-10-13, Steve: "fully
revise the paper plan and let's continue".)

1. **C1. The usual null test cannot tell habitat from clustered collecting;
   a null that keeps the finds' own clustering and stays on surveyed sites
   cuts false passes more than tenfold, to near but not within the nominal
   5%, at a large cost in power.** On simulated species whose detections
   follow geography and collecting effort alone, collected at MycoMap's real
   survey sites (800 per learner), nulls scattered site by site passed
   75.1% for Maxent and 81.8% for random forests, rising from 29–49% at
   20–29 sites to 99–100% at 200 or more. Shifted nulls passed 5.8% (95%
   interval 4.3–7.6) and 4.9% (3.6–6.6). The registered criterion, an upper
   bound at or below 5% overall and a rate at or below 5% in every site
   band, was met by neither learner nor, by the fallback, in any single
   band, so **C1 is not supported as registered**; Maxent's rate was
   highest, 10.7%, at 200 or more sites, where nearly every shifted null was
   a best-effort placement. The shifted null's power was low: no species
   with a weak habitat signal passed it, strong-signal species passed
   12–28% (Maxent) and 8–18% (random forests), and broad habitats passed
   less often. Passing still picked out maps much closer to the true
   habitat (median map-to-truth ρ 0.90 against 0.61 for Maxent). Structure-
   keeping nulls are not new (Beale et al. 2008; Osborne et al. 2022; Ridder
   et al. 2024); what is new is measuring both their error rates against
   known truth under target-group sampling, and grading thousands of maps
   with them. On the atlas's real models, a standard test (19 scattered
   nulls) passes about 36%, and 84% of those (95% interval 82–86) are not
   shown to beat collecting by the shifted null. [E1, registered, read out
   2026-10-29; E1c, descriptive, read 2026-11-04.]
2. **C2. The grade predicts how a map does on records it never saw, and
   strong maps beat distance to known records, modestly.** Of the later
   finds in a hindcast, strong maps placed 91.4% in their top half, weak
   maps 87.0% and failed maps 78.4% (strong − failed 13.0 points, 95%
   interval 9.0–17.2). On the same places strong maps placed 4.4 points
   (1.5–7.6) more than a map of distance to the taxon's known sites; the
   mean rank of finds did not differ, and at new places (more than 5 km
   from a training site) the gain's interval reaches zero. The gain appears
   to come from finds more than 100 km away (descriptive, no interval);
   near known records distance alone does as well. Weak maps, and both
   looser tiers within them, do no better than distance. Within taxa of
   like size the strong-over-failed ordering holds at 5–49 sites
   (exploratory). [E2, E6b and the E2 re-scores done. Most later finds
   were collected before the cutoff and validated later; the registered
   set of finds both collected and validated after it is too small to test
   strong maps (18 ranked places), so the prospective test is E3, PENDING.]
3. **C3. Labelling records by their approved DNA sequence widens what can
   be mapped; it does not make maps of the same taxa predict better.** In a
   paired hindcast of both labellings, maps under DNA names and under the
   records' own names ranked later finds equally well (DNA minus record
   name, top-half share −0.003, 95% interval −0.011 to 0.005; 550 taxa;
   registered H9 not held), even with each find's DNA name as the truth,
   which favours the DNA side, and also when each side was scored on its
   own labelling (−0.004, −0.012 to 0.004). By the registered rule, C3
   narrows to coverage: half the modelled taxa (3,193 of 6,369, 50.1%) and
   45% of those with a strong map (213 of 470) carry only a provisional
   name, a DNA-defined lineage with no formal epithet, and exist as
   distinct taxa only under DNA labels (E16). DNA names another species or
   genus for 1.8% of records overall (1.1% of iNaturalist records, 7.0% of
   Mushroom Observer's and 32.5% of MyCoPortal's; E9, descriptive). A comparison with
   morphology-named records (GBIF, E6c, P2) is not part of this claim; if it
   runs, it is a Discussion point.
4. **C4. An automated, open pipeline, designed to rebuild nightly, can do
   this at continental scale, and says which maps to trust.** The frozen
   release holds 9,041 models of 6,369 taxa; 576 models of 470 taxa (7.4%
   of modelled taxa) are strong, and none of the 52 taxa with 100 or more
   sites. Taxa with 3 to 19 sites, fitted only with ensembles of small
   models, are 79% of those modelled; at 3–4 sites 2.1% are strong and 45%
   of the ensembles fail, so counts are given with them apart. The nightly
   has been off since 2026-10-07 and is planned to resume in November 2026
   under the frozen release's (v1) rules; "nightly" is claimed only once it
   has run [CHECK]. The strong share is stated plainly: most maps are
   weak or failed, and they are still published, drawn faint with their
   grade, because the grade is the contribution, not the map count. Every map
   is versioned, citable and reproducible from a pinned container and
   archived data; a grade is reproduced exactly on the same processor
   family and changes for about 0.4% of models on another. [Grade counts
   done (3.3); E12 done; E16 descriptives PENDING]

**Q1 (pre-declared question, not a claim). Do the maps carry habitat
information another system can use?** The registered test: used as the place
signal for MycoMap Vision's photo identifications, a continent-wide
projection of strong maps, weighted by trust, against no place signal
(species top-1 better overall, and not worse by more than 2% for finds
300–1,500 km from the nearest DNA record). Pre-declared before any result
(Vision repository, `docs/atlas-environment.md`). The outcome is reported
either way, a null result included. Q1 is the first section cut if the
monograph runs long. [Answered: yes, weakly; Results 3.9]

Secondary: ensembles of small models give maps from 3 sites with labels that
say how little such a map can claim (E7a, E18); host trees and soil pH matter
most for ectomycorrhizal fungi, climate for the rest (E8).

---

## Abstract

*Draft, 2026-10-29 (≤ 350 words, no citations or URLs, as the journal
requires). E1, E2, E6b, E9, the grade counts and Q1 are in; E1c is a
placeholder.*

Automated pipelines now fit distribution models for thousands of species,
but they report each map's skill with scores that clustered collecting
inflates, and the usual null test does not correct for it. Fungi add a
second problem: morphological names often hide several lineages. We built
MycoMap Atlas, which maps the North American macrofungi defined by an
approved DNA sequence that have at least three survey sites in 133,235
validated community-science records of 16,252 taxa, designed to rebuild
nightly [CHECK: the nightly is off; planned to resume November 2026].
Four kinds of model are fitted against the other places people collected
and sequenced, scored on spatially blocked folds, and graded against null
species that keep each map's own clustering. On simulated
species collected at the real survey sites, the usual scattered null test
passed 75–82% of species with no habitat signal, and nearly all with 100 or
more sites; the clustering-preserving test passed 5–6%, near but above the
5% we had set, and detected only 8–28% of species with a strong habitat
signal and none with a weak one. Of
the atlas's 9,041 models of 6,369 taxa, 576 across 470 taxa were graded strong; the
usual test would pass about 36% of them, and 84% of those are not strong. Maps
graded strong placed records validated after the training cutoff in their
top half 91% of the time, against 78% for failed maps and 87% for a map of
distance to known records on the same places, a modest gain in top-half
share alone that appeared at finds more than 100 km away (descriptive);
weak maps did no better than distance. Naming records by
their DNA sequences rather than their own names did not change how well
maps of the same taxa predicted later finds, but half the modelled taxa
have no formal name and can be mapped only by DNA. In a
pre-registered test, the maps helped a photo-identification model place its
answers only slightly, and no more than distance to known records. We end
with five recommendations for automated atlases. Maps, models,
layers and code are archived with DOIs.

---

## 1. Introduction

*Prose draft, trimmed 2026-10-21 (~800 words). Citations are author–year;
the verified list is `references.md`. [CHECK] marks a fact still to source.*

Species distribution models now sit behind conservation assessments, survey
planning and biogeography, and pipelines fit them for thousands of species
at a time (Araújo et al. 2019). Fungi are largely absent from this work.
Most fungal species have never been mapped, and few have been assessed for
extinction risk (Hao et al. 2020; Mueller et al. 2022; Niskanen et al.
2023). Two features of fungal records stand in
the way, and both also affect automated atlases of other groups: the names
are unreliable, and the records are clustered where people collect.

The first is names. Many fungal morphospecies hide several lineages with
different ranges, and one lineage can carry several names in different
regions (Geml et al. 2006; Yahr et al. 2016). A map fitted to a
morphological name averages over whatever the name covers, and it is
confidently wrong where the lineages part. DNA barcodes resolve many of
these cases (Schoch et al. 2012), and community science now
produces sequenced, georeferenced collections at a continental scale, each
name accepted only after validators compare its sequence with reference
data. Many lineages found this way have no formal name yet, only a
provisional name for a cluster of sequences. They can still be mapped, as
long as a map belongs to its set of records rather than to a name that may
later change.

The second is clustered collecting. Records concentrate where collectors
and sequencing projects are: in the data used here, four states and
provinces, California, Indiana, Michigan and British Columbia, hold half
the records. A target-group
background compares a species' records with other records collected the same way
(Phillips et al. 2009). Spatially blocked cross-validation scores a model on
whole regions it did not see (Roberts et al. 2017; Valavi et al. 2019).
Neither makes a score absolute: near a cluster of records almost any
smooth predictor separates it from its background, so a model can score
well without learning habitat:
predictors made from paintings matched real environmental layers for many
species (Fourcade et al. 2018). A map's score alone therefore cannot say
whether the map knows anything.

The usual check is a null test: the model is refitted on null species of
randomly drawn occurrences, and its score must beat theirs (Raes & ter
Steege 2007). Null occurrences scattered one by one, however, lose the
clustering the real species has, so under clustered sampling they set a bar
that clustering alone can clear. Null patterns that keep spatial structure
were proposed in macroecology, where they found most bird–climate
associations no better than chance (Beale et al. 2008). That result was
disputed, partly because shifted patterns keep the environment's own
structure and may be too strict (Araújo et al. 2009; Peterson et al. 2009;
Beale et al. 2009). Structure-keeping nulls are now
available for distribution models, as simulated occurrences that keep
within- and between-species structure (Osborne et al. 2022) and as
environmental layers shifted and rotated under the sampling area (Ridder et
al. 2024). What is still missing is a measurement of how often each kind of
null test passes a species with no habitat signal, and how often it passes
one with a signal, under realistic target-group sampling. Without them an
atlas cannot say how far to trust a map that passed. Large atlases vet
their maps, eBird Status and Trends by its models' predictive performance
(Fink et al. 2020) and Map of Life by combining expert and point data
(Jetz et al. 2012), but, as far as we know, none reports how often the
checks that grade its maps pass a species with no habitat signal. A habitat model should also beat a model that
knows only how far a place is from known records (Bahn & McGill 2007).

This paper describes MycoMap Atlas, which maps the North American macrofungi
that are defined by DNA in its validated records and have enough sites to
fit a model, from validated
community-science collections, and is designed to rebuild them every
night. Its
central method is a trust grade from a null test whose error rates are
measured on simulated species. We make four claims. First
(C1), on virtual species collected at the atlas's real survey sites, the
usual scattered null test passes most species that follow no habitat at
all, while a null that keeps each species' clustering and stays on surveyed
sites cuts false passes more than tenfold, to near but not within the
nominal rate, at a large, measured cost in power.
Second (C2), the grade this test gives each map (strong, weak or failed)
predicts how the map ranks records validated after it was made, and only
strong maps beat distance to known records, by a modest margin. Third (C3),
labelling records by their approved sequence rather than by the record's
own name does not make maps of the same taxa predict better, but it is the
only way to map the many taxa that have no formal name. Fourth (C4), the whole pipeline runs automatically at a
continental scale and says which of its maps to trust: most are weak or
failed, and they are published with that grade rather than hidden. We also
report a test registered in advance: whether the maps carry habitat
information that a photo-identification model can use (Q1). The maps,
models, layers and code are archived for reuse, and the identifiers of
every training record will be.

---

## 2. Materials and methods

*Main text kept to the method's essentials (~1,700 words); every detail is
in Appendix S1, and the ODMAP protocol is its Section S1. Numbers that
describe the data are re-read from the frozen release before submission.*

### 2.1 Records and DNA-defined taxa

*Scope.* Macrofungi here are fungi with fruiting bodies visible to the eye,
plus the commonly encountered microfungi found with them (rusts, smuts,
mildews, moulds). The data are not filtered to that scope: by MycoMap Vision's
lists, about 0.4% of the frozen pull's records and 2.2% of its names are slime
moulds, lichens or other microfungi, as are 39 of the 9,041 models and 1 of the
470 strong taxa; they stay in (Appendix S1: Section S2).

A record trains a model only when its name is confirmed by DNA: it is marked
"Validated" in at least one MycoMap validation project, by a person who
reviewed its sequences against reference data or by an automatic rule that
accepts only decisive DNA evidence (83.6% of training records carry a
person's verdict [provisional]). Records come from iNaturalist, Mushroom
Observer, MyCoPortal, GenBank and MycoMap's own sequencing, all held on
mycomap.org. Photo identifications, herbarium names and unassessed records
are excluded.

The name is the one on the record's approved sequences, not the record's
own, which is often not updated after sequencing; a record whose sequences
disagree, or name only a genus, is left out. Provisional names (sequence
clusters without a formal name, such as *Mycena* sp. 'IN10') count as taxa,
and half the modelled taxa (50.1%) carry one. A model belongs to
its record set, not its name: each taxon's records are hashed into a
fingerprint, and a model is refitted when the fingerprint changes.

Coordinates must be present, not obscured and accurate to 1 km where an
accuracy is recorded (Mushroom Observer and MyCoPortal records have their
own 5 km rules), in the United States, Canada, Mexico, Puerto Rico or the
US Virgin Islands. The frozen pull holds 133,235 records of 16,252 taxa.

*Data errors found and removed.* Two checks before the freeze removed 76
records whose name or place was wrong: 22 Mushroom Observer specimens
linked to unrelated iNaturalist observations (one a striped skunk, named
*Clitocybe deceptiva* by its fungal sequence), and 54 records of plants,
animals and a bacterium named by sequences from pooled host samples or
contaminants. The pipeline did exactly what it was built to do with wrong
links, which is why the paper reports data errors as well as model errors.
Validation, every eligibility rule with its counts, both cleanings and the
query details are in Appendix S1: Section S2.

### 2.2 Predictors, survey sites and models

Everything is modelled on a North America Albers Equal Area Conic grid of
5 km cells, with 69 predictors in eight layers: climate (WorldClim 2.1; Fick
& Hijmans 2017), elevation and terrain, topsoil chemistry and texture
(SoilGrids 2.0; Poggio et al. 2021), land cover (ESA WorldCover; Zanaga et
al. 2021), forest type (NALCMS; CEC 2023), and the share of a cell's trees
in each of 29 host genera from the United States and Canadian forest
inventories (Wilson et al. 2018; Beaudoin et al. 2014) (Appendix S1:
Section S3).

Records of all taxa are gathered into survey sites by 5 km distance
thinning. For each taxon a site is a detection if any of its records is
that taxon and a non-detection otherwise, so the background is where people
collected and sequenced other fungi (a target group; Phillips et al. 2009),
within 500 km of the taxon's sites. Taxa with 3 to 49 sites are fitted
with an ensemble of small models (ESM; Breiner et al. 2015); from 20 sites
also with Maxent (maxnet; Phillips et al. 2017) and a down-sampled random
forest (Valavi et al. 2021); and from 50 sites also with boosted trees. Settings are
tuned by nested spatial cross-validation, with blocks sized from each
taxon's spatial autocorrelation (Valavi et al. 2019), and every model is
scored on whole held-out blocks by AUC against non-detection sites and the
Boyce index (Hirzel et al. 2006). Maps are coloured by rank inside each
model's area of applicability (Meyer & Pebesma 2021). Settings, predictor
selection, effort handling and maps are in Appendix S1: Section S4.

### 2.3 The null test and the grade

A held-out score cannot say whether a map knows anything, because clustered
records are easy to separate from their background with almost any smooth
predictor (Fourcade et al. 2018). Each model is therefore refitted, with the
same untuned settings and folds, on null species. In the *shift* design, the
taxon's own detection sites are rotated by one random angle and moved together
to another surveyed place, and each point is snapped to a survey site: the
pattern's clustering is kept and its tie to environment is broken. In the
*scatter* design, used until October 2026 and close to common practice (Raes &
ter Steege 2007), null detections are drawn site by site. Up to 99 nulls are
drawn, and the sequential test of Besag & Clifford (1991) stops once five
match the map. With 99 nulls the test resolves p in steps of 0.01, and a grade
is one test at α = 0.05 on one random spatial fold split, so a model near the
line can change grade when it is refitted: from the null draws alone, or
because a changed record re-deals its folds and nulls (Section 3.8).

A model is **strong** when its held-out AUC beats its shifted nulls at
p ≤ 0.05 and its Boyce index is above zero; **weak** when it ranks held-out
ground better than chance (AUC above 0.5 and Boyce above zero) without
passing; and **failed** otherwise. Only strong maps feed anything that
makes a claim (combined maps, state lists, the location prior for MycoMap
Vision); weak and failed maps are published faint with their grade. Weak
maps were split, before any independent test, into two looser tiers:
moderate (shift p ≤ 0.20) and indicative (the rest), with registered bars
for showing them as labelled maps (Appendix S1: Section S5). After the
comparison with distance (Section 3.4) one rule was added, and it was chosen
after seeing that result: a grade carries downstream claims only if it ranks
later finds better than the distance-only map. Only strong does, so both
tiers are drawn as weak maps.

### 2.4 Calibrating the null test on simulated species

Simulated species are given a habitat, a response to two or three real
predictors, and then "collected" at MycoMap's real survey sites: each real
record at a site is the simulated species with a probability proportional to
the habitat there, so they inherit the real pattern of effort (Zurell et al.
2010). *Geography* species instead follow distance from one or two centres
and ignore the environment, so any pass is a false pass. Each goes through
the production training table, folds, fits and null test. The study
(pre-registered; Appendix S1: Section S5) crosses five site bands, two
habitat breadths and two signal strengths for 1,200 habitat species, with
800 geography species and 840 small-site species, for Maxent, random forests
and the small-model ensembles. It reports the false-pass rate and power of
each null design with Wilson intervals, and how closely passed and failed
maps match the true habitat.

### 2.5 Independent tests and baselines

Two tests use only records the maps never saw. In the **hindcast**, the
whole pipeline, null tests included, is rerun on the records first validated
on or before 17 August 2026, and the records first validated after it are
scored on those maps. In **prospective tracking**, each day's newly validated
records are scored on the release live when the day began; Atlas trains only
on validated records, so no find can have trained the map it is scored on.
Each find, counted once per taxon and 5 km cell, is scored by its rank on
the map (half land in the top half by chance), the share in the top tenth,
the Boyce index, and whether it outranks the cells where other taxa's finds
landed in the same period, so that 50% is no better than knowing where
people collect. Results are reported by grade, pre-registered with the
criteria for supporting the grade's claim (Appendix S1: Section S6).

Atlas is compared on the same finds with two baselines (Appendix S1:
Section S7). The first knows only the distance to a taxon's known sites
(Bahn & McGill 2007; Hijmans 2012): a sum of Gaussian kernels over its
training survey sites, with the bandwidth (5 to 400 km) chosen on the
taxon's own spatial folds, re-ranked over each model's area of
applicability so that the two are scored on the same places. The second is Maxent as commonly run (default settings, a
random background, random cross-validation and a scattered null test).

### 2.6 Releases and reproducibility

A server pulls eligible records nightly and refits only taxa whose fingerprint
or settings changed, on spot instances running one pinned container; each
release is content-addressed and records the code commit, package versions,
layer builds and pull fingerprint, and archived releases carry Zenodo DOIs.
Atlas publishes no record's coordinates: the frozen release's maps are on a 5
km equal-area grid and collection locations appear only as 0.1° cells. Until 7
November 2026, a per-taxon fingerprint and a per-model seed, computed from the
records' exact coordinates, were also published; the 19 October 2026 version
of the models record holds them, and the version of 14 November 2026
(doi:10.5281/zenodo.24214060) leaves them out (section 4.1). Records whose
location iNaturalist or Mushroom Observer hides, obscures or may hide, as of
the release's privacy list (13 October 2026), are left out of the frozen
release's record cells. On one processor family a rerun reproduces the release
byte for byte: 507 drawn models, refitted twice in different orders and worker
splits, matched it on all 507 (E12). The test found one fault on the way:
glmnet's settings are global to an R process, so a small-model ensemble fitted
after a Maxent model in the same worker inherited Maxent's. Production fits
each learner in its own pool of workers, so by construction no released map is
affected, which the surviving shard logs and a first rerun matching the
release confirm; each fit now sets its own. On the other processor family, 502
of the 507 refits were identical and 505 kept their grade (one failed → weak,
one weak → strong). Weighted back to the whole release, about 0.4% of grades
would change on the other family (95% interval 0.0–1.2%; Cohen's κ 0.99); no
ensemble of small models differed, and 4.7% of the full-design models did. The
five that differed, Maxent and random-forest models at 20 to 49 sites, are all
and only the models whose spatial block, estimated from a variogram, differed
between the families; none of the 277 models with the same block differed (95%
upper bound 1.4%). Shown for the 507-model sample. Later releases record each
taxon's block once and reuse it, so a refit on either family uses the same
folds (Atlas main c56d2dc) (Appendix S1: Section S10, which also gives the
cost and time of every run).

### 2.7 Pre-declared question: a place signal for photo identification

Whether the maps carry habitat information another system can use was
tested as registered before any result (Vision repository,
`docs/atlas-environment.md`, version b78609d): MycoMap Vision's photo
identifications with the continent-wide projection of strong maps,
weighted by trust, as their place signal, against no place signal, on
records first validated after 17 August 2026, with Atlas refitted on the
records before that date (Appendix S1: Section S9).

---

## 3. Results

*Numbers come only from the registry entries in `docs/experiments`. Done:
3.3 (grades), 3.4 (E2, E6b), 3.9 (Q1). Each other subsection names its
figure or table and the analysis that fills it.*

### 3.1 The records and the taxa (E16)

*Descriptive (E16, `2026-10-28-e16-descriptives.md`).* The frozen pull
holds 133,235 records of 16,252 taxa: 94.9% from iNaturalist (15,034
taxa), 3.8% from Mushroom Observer, 1.2% from MyCoPortal and a few from
mycomap.org's own sequences and GenBank. Most taxa have few sites (distinct
1 km cells): median 2, quartiles 1 and 6, 90th percentile 16, maximum 325;
6,810 taxa have three or more, 1,341 twenty or more and 328 fifty or more.
Half the modelled taxa carry only a provisional name (Section 3.6).
Records are concentrated: California (14.6%), Indiana (12.8%), Michigan
(11.8%) and British Columbia (9.7%) hold half of them. A record waits a
median of 243 days from observation to its first validation on
iNaturalist (quartiles 146–470) and 920 days on Mushroom Observer
(375–1,364); for MyCoPortal's herbarium specimens and the sequence records
the observation date is not a field date, so no lag is given. → **Table
1**; detail in S2.

### 3.2 Calibrating the null test (E1)

*Registered (`2026-10-13-prereg-e1-null-calibration.md`, Result,
2026-10-29).* 2,840 simulated species were collected at the frozen pull's
real survey sites with its real effort: per learner, 800 geography species
(detections around one or two centres, no habitat in their making) and
1,200 habitat species (two breadths × two signal strengths) in five site
bands for Maxent and random forests, and 840 species at 3–19 sites for the
ensembles of small models. All were scored.

*False passes.* Scattered nulls passed 75.1% of geography species for
Maxent (72.0–78.0) and 81.8% for random forests (78.9–84.3), rising with
sites from 28.8% and 49.4% at 20–29 sites to 99.4% and 100% at 200 or more
(trend p < 10⁻³⁹). Shifted nulls passed 5.8% (4.3–7.6; 46 of 799) and 4.9%
(3.6–6.6; 39 of 800). By band, Maxent's rate was 3.8–5.6% up to 199 sites
and 10.7% (6.8–16.5) at 200 or more; random forests' 2.5–6.3%. Neither
learner met the registered bound, and no band had the two or fewer false
passes of 160 that a band-level bound at 5% needs, so C1 is not supported,
as registered or by band (the band decisions are uncorrected for testing
five bands). At 100 sites and more, nearly every shifted null was a
best-effort placement (91–97% of nulls drawn), and the 200+ band is where
Maxent's false passes were highest.

*Power.* Shifted nulls passed no weak-signal habitat species (0 of 599 for
Maxent, 0 of 600 for random forests), in any band. Strong-signal species
passed 20.9% and 13.2% overall, rising with sites from 11.7% to 28.0%
(Maxent) and 10.0% to 18.3% (random forests). Power fell with habitat
breadth (logit −10.7 and −10.4 per unit realised breadth; p < 10⁻⁸; H1c),
and among narrow habitats rose with sites (H1d). The registered test that
strong beats weak (H1f) cannot hold under complete separation, so that
difference rests on the counts.

*Selection.* Habitat maps that passed the shifted null were much closer to
the true habitat: median map-to-truth ρ 0.901 against 0.606 for Maxent
(difference 0.295, 0.264–0.318) and 0.761 against 0.639 for random forests
(0.123, 0.088–0.153; H1e).

*Small samples.* At 3–19 sites the ensembles' shifted nulls passed 1.7% of
geography species (0.8–3.6) and 3.3% of strong-signal habitat species; the
scattered nulls passed 16.9%. Below 20 sites neither test passes much.

*Looser tiers.* At or above the moderate tier, 20.4% (Maxent) and 17.1%
(random forests) of geography species passed, above the 10% bar stated
before any run for a tier to carry downstream claims, and the indicative
tier passed 95–97%. E1 thus reaches the same verdict on the looser tiers
as the distance comparison (Section 3.4) by an independent, pre-stated
route.

A pilot before the freeze (49 geography and 50 habitat species, Maxent
only) had suggested 2% for the shifted null; the full study's 5.8% replaces
it. → **Figure 2** (draft 2026-11-04: `figures/fig2.svg`, made by
`figures/fig2.py` from the registry numbers, table view
`figures/fig2-data.md`): false pass of scattered and shifted nulls by site
band and learner; the shifted nulls close up, with Wilson intervals and the
5% bar; shift power by band for strong-signal species, and none for weak;
map-to-truth ρ of passed and other maps. Every cell,
the best-effort shares and the tiers in S5.

### 3.3 What the atlas contains (E16)

*Provisional facts (2026-10-13; re-read from the frozen release before
submission).* Lineage: R_main 20261013T061352Z-78dd82de (job 20261013T022520Z-2cb67f32,
image 0a9dde4) → targeted refit 20261013T063926Z-375d779c (job
20261013T062143Z-2ffed182: *Clitocybe deceptiva* × 4 learners, *Agaricus
bitorquis* × 3, same image and settings) → *Elaeagnus umbellata* retired
20261013T133737Z-79fe85f3 (job 20261013T133656Z-6a0564db) → full-view
refresh 20261013T155140Z-026d3a26 (job full-20261013T140649Z-5cf5b864, image
8b8566f; 573 full views replaced, 3 Maxent models kept, listed in the
release record) → finished (v5) **20261013T191324Z-fa1b4198** = the frozen
release (continent export, prior, privacy-filtered cells: 130,466 records).

*Grades (`docs/experiments/2026-10-19-grade-tiers-fa1b4198.md`).* The frozen
release holds 9,041 models of 6,369 taxa. A further 441 taxa with three or
more sites were refused (412 of them at 3–4 sites), and 9,442 of the pull's
16,252 taxa have fewer than three sites. Of the models, 576 are strong
(ensembles of small models 365, Maxent 121, random forests 85, boosted trees
5), 6,667 weak, 1,797 failed and 1 untested; 470 taxa have a strong map, 7.4%
of those modelled and 2.9% of all. Each of these grades rests on one spatial
fold split and one test at α = 0.05, and grades near the line move between
refits (Section 3.8). Most models that are not strong miss on the null test
alone (7,073 of 8,465). The strong share of taxa rises with sites from 2.1% at
3–4 sites to 16.4% at 20–49, then falls to 8.0% at 50–99, and none of the 52
taxa with 100 or more sites has a strong map: their best models score below
their own shifted nulls on average (median z −1.36), although their held-out
Boyce is high (median 0.84). At a given number of sites, taxa whose sites fell
in more 100 km blocks were strong less often; sites and blocks are tied by
construction, so this is not read as an effect of spread (descriptive,
`2026-11-20-pass-by-sites-and-spread.md`; Appendix S1: Figure S1). At 3–4
sites, 45% of the small-model ensembles fail (median held-out AUC of those
0.41). Counting the looser tiers, 1,816 taxa (28.5%) have a strong or moderate
map and 4,856 (76.2%) at least an indicative one; neither tier beats distance
to known records (Section 3.4), so both are drawn as weak maps. Every count by
learner, band and tier is in S4.

[PENDING: strong maps by guild and region; combined maps; share of reach
inside the area of applicability.]

*The standard test on the real models (E1c; descriptive,
`2026-10-13-plan-e1c-standard-test-real-models.md`, Result).* On a sample of
1,083 models stratified by learner, site band and grade, and weighted back
to the release, the old production test (19 scattered nulls, the model's
untuned settings) passed 35.7% (31.9–39.8), against 6.4% graded strong.
Of the models it passed, 84.2% (82.2–85.9) are not strong, from 81% for
Maxent and the ensembles to 98% for boosted trees, and 95–100% at 50 or more
sites. In the other direction, 11.2% (6.7–16.2) of strong models fail it,
nearly all of them small-site ensembles. → **Table 1**, **Figure 4** (example maps across grades); detail in S4.

### 3.4 How the maps did on records they never saw (E2, E6b, E3)

*Hindcast (E2, E6b; pre-registered, results as registered).* Refitted on the
124,955 records first validated by 17 August 2026, the pipeline fitted 8,606
models (509 refused); the records validated after the cutoff gave 7,509
later-find places (taxon × 5 km cell) across 3,655 taxa. Strong maps placed
91.4% of later finds in their top half (95% interval 88.6–94.2; 214 taxa),
weak maps 87.0% and failed maps 78.4%; the strong − failed difference was
13.0 points (9.0–17.2; 735 taxa). Strong maps also put 78.5% of finds
(76.3–80.6) above the cells where other taxa's finds landed, against 71.7%
for weak and 67.2% for failed maps, and 49.6%, 45.7% and 34.3% in their top
tenth. All three registered criteria hold. The order of the grades, not the
distance from 50%, is the evidence: even failed maps place most later finds
in their top half, because later finds cluster near earlier ones.

On the same places, the distance-only map placed 87.1% of strong-map finds
in its top half, so strong maps placed 4.4 points more (1.5–7.6; 202 taxa).
The gain is in the top-half share only; the mean rank of finds did not
differ (+0.004, −0.017 to 0.027). It came from far finds: within 25 km of
known sites distance alone did as well or better (97.4% against 100%), from
25 to 100 km the two tied (92.8%), and from 100 to 500 km strong maps led
(76.0% against 61.1%; descriptive, without intervals). At places more than
5 km from any training site the gain was about the same (+4.8 points) but on
fewer places, and its interval reached zero (0.0–10.0; 168 taxa). Weak maps
ranked later finds below the distance map (87.0% against 89.4% in the top
half), and so did both looser tiers, although each cleared its registered
bar against chance: moderate −1.4 points (−3.3 to 0.5; 628 taxa),
indicative −2.6 (−3.9 to −1.4; 1,571 taxa). Four training records later
found to have been validated after the cutoff were kept out of the test
finds (none was among them), and the one affected small-site model was
refitted without its record before scoring (Appendix S1: Section S6).

*Re-scores (2026-10-26).* Most later finds were collections made long
before they were validated: 7,913 of them were observed before the cutoff.
The registered secondary set, finds both collected and validated after it,
holds 337 places of 285 taxa, and strong maps rank only 18 of them, below
the 30-place minimum, so H2a–H2c are untested on it (not failed); weak maps
placed 0.894 of their places in the top half and failed maps 0.796, and the
three tier hypotheses hold there too. Within taxa of like size
(exploratory), strong maps ranked later finds above failed maps at 5–19
sites (+0.179, 0.096–0.259) and 20–49 sites (+0.090, 0.038–0.142); at
50–99 the interval includes 0, and the smallest and largest bands have too
few places. So the ordering is not an artefact of strong and failed maps
belonging to taxa of different sizes, at least where most taxa are.

*Prospective test (E3, registered).* [PENDING read-out about 2026-12-16:
finds first validated 2026-10-14 to 2026-12-15 on the published maps, by
grade and against the distance map.] Under the
grading live before the rebuild, records first validated 3–12 October at new
sites fell in the maps' top half 82% of the time, and maps that passed
the old scattered-null test barely beat those that did not (beats-effort
0.67 against 0.63), as C1 predicts (exploratory;
`2026-10-18-tracker-backfill-old-grading.md`).

→ **Figure 3** (draft 2026-10-25: `figures/fig3.svg`, made by `figures/fig3.py`
from the registry numbers, table view `figures/fig3-data.md`; panels a and b
drawn, c waits for E3): (a) top-half shares by grade, each beside
the distance map on the same places, with the registered interval; (b) strong maps against
the distance map by distance band (5–25, 25–100, 100–500 km); (c) prospective
finds by grade (E3). Every split (new and known places, top tenth, Boyce,
tiers, inside and outside the area of applicability, combined maps, beyond
reach) in S6. Boyce is reported in S6 only: it is near 1 for every grade on
these finds and does not separate them.

### 3.5 Against standard practice (E6)

*Maxent as commonly run (E6a; descriptive, `2026-10-13-plan-e6a-default-maxent.md`,
Runs).* Fitted with maxnet's defaults against 10,000 random background
cells in each taxon's accessible area (not the surveyed sites), with random
cross-validation and the usual null test (training AUC against 19 null
species drawn uniformly), to the 1,260 hindcast taxa with 20 or more
sites, default practice passed its own test for 1,002 of the 1,014 taxa
with later finds (99%), and reported a median cross-validated AUC of 0.89
(10th–90th percentile 0.82–0.95) that barely tracked how its maps did on
later finds (median 0.867 for the 12 taxa whose maps put fewer than half
their later finds in the top half, 0.894 for the 896 that put 90% or
more). Paired with Atlas's model of the same taxon on the same places, the
default map re-ranked over the Atlas model's area of applicability
(exploratory), default practice ranked later finds higher on the map's own
cells (mean rank +0.071, 0.044–0.097, against strong maps; top-half share
+0.029, −0.009 to 0.069) but outranked other taxa's later finds less often
than strong maps (beats effort −0.060, −0.087 to −0.034) and weak maps
(−0.037, −0.045 to −0.030), and no differently from failed maps (−0.012,
−0.034 to 0.010). A model fitted against a random background learns where
people collect, and later finds are collected there too: a rank on the
map's own cells rewards that, and a comparison with other taxa's finds in
the same period removes it. By that measure, default practice's maps do
no differently from Atlas's failed ones, while its own test passes almost all
of them. → **Figure 3** (baselines beside the grades); detail in S7.

### 3.6 What sequence names change (E9, E16)

*Paired hindcast (E9; registered, `2026-10-13-plan-e9-record-names.md`,
Result).* Every taxon whose record set differs between DNA names and the
records' own names was fitted under both labellings in one private
hindcast on one image and processor family, the record-name model reusing
its DNA pair's spatial block (DNA side 1,852 models fitted and 52 refused;
record side 1,860 and 44). Of the 978 taxa paired at planning, 550 had
later finds ranked by models on both sides. The registered estimate, the
paired difference in top-half share of later finds with each find's DNA
name as the truth, was −0.0027 (95% interval −0.0106 to 0.0050; 1,176
models), so H9 does not hold: there is no detectable difference. Scoring
each side on its own labelling gave the same answer (−0.0038, −0.0120 to
0.0041). Both sides placed about 87% of later finds in their top half and
beat collecting effort about 70% of the time, at new and known places
alike; record names gave slightly more strong small-model ensembles (63
against 43), a descriptive count. Half the modelled taxa (3,193 of 6,369, 50.1%) and 45.3% of
those with a strong map carry only a provisional name, and the share falls
with sites, from 60.6% at 3–4 sites to 21–24% at 50 and more
(`2026-10-28-e16-descriptives.md`, Part 1). Comparing the two releases
(descriptive): DNA names another species or genus than the record's own
for 2,201 of 124,955 records (1.8%), from 1.1% of iNaturalist records to
7.0% of Mushroom Observer's and 32.5% of MyCoPortal's (519 of 1,596
records, its two .org spellings combined); 1,331 taxa changed
their record set. The 1,702 paired maps agreed closely (median Spearman
0.958, Schoener's D 0.957), but grades moved more than maps: 84.7% of pairs
kept their grade, and of 77 maps strong under DNA names and 99 under record
names only 44 were strong under both. → detail in S8. (E6c, morphology-named GBIF models, if
run, goes to the Discussion.)

### 3.7 What drives the maps (E8)

[PENDING: permutation importance by predictor group, ectomycorrhizal vs other
guilds, strong maps only.] → Appendix S1: Section S3 only (one sentence in the main text).

### 3.8 Stability across nightly releases (E11)

*Descriptive and exploratory: measured after the flips were seen, on one pair
of releases.* The first timed nightly (20261119T110027Z-7f37e0fd) refitted the
models of taxa whose records had changed since the release before it
(20261118T112141Z-42873a81). Of the 2,174 models graded in both, 136 (6.3%)
crossed the strong line: 79 left strong and 57 joined. Counting new and
departed models, strong went from 630 to 617 across the release. Flips per
refit fell with site count for the full models, from about 0.09 at 20–29 sites
to 0.02 at 100–199, and stayed near 0.08 for ensembles of small models from 5
sites up. Strong maps sat close to the line: of the 169 strong before, 66
(39%) had 3 or 4 of their 99 nulls doing as well as the map (p 0.04–0.05). If
a refit changed only the null draws, about 70 flips would be expected (38 out,
32 in). A likelihood-ratio test on each flip found 54 consistent with one
unchanged chance, 28 borderline, and 52 where it moved. The moves mostly
followed one to a few new detection sites, which re-deal the taxon's spatial
folds and null draws. In 2 more flips, the Boyce index crossed zero
(`2026-11-19-e11-grade-stability.md`). Near the line, then, a grade from one
fold split and 99 nulls is not stable from one night to the next. Map
agreement between the two releases was not measured. A test that pools five
fold splits and draws up to 199 nulls near the line was then measured on E1's
species with no habitat signal (E1d; declared after the fact,
`2026-11-21-null-rule-calibration.md`). It passed 6.5% of them for Maxent and
6.6% for random forests, against 5.8% and 4.9% under the frozen release's
test, and 11–13% at 200 or more sites. It is held until its cut-off is
corrected and checked on fresh virtual species, and the nightly keeps the
frozen release's test. Details: Appendix S1: Section S10.

### 3.9 Q1: maps as a place signal for photo identification (E21, E22)

Registered before any result and reported as it came out
(`2026-10-18-q1-atlas-arms.md`): with Atlas refitted on records validated
by 17 August 2026 (414 strong taxa; only 7.1% of the 12,872 validation
finds have a strongly mapped true taxon), the declared primary arm, the
continent-wide projection of strong maps weighted by trust, raised species
top-1 from 53.8% to 54.3%. The declared test passes (McNemar p = 0.0001),
but mostly because the declared selection fell back to photos alone. Used
alone, the maps added 1.3 points and held the far-find band; but against
the distance kernel over the same DNA records that they were meant to
replace, they lost 0.2 points (55 fixed, 83 broken), on mapped truths at
matched depth. Beyond 500 km the projection was not supported (inside the
area of applicability 39% of 41 finds ranked at or above the median, 95% CI
26–54%; outside it, Boyce −0.26). The habitat rank does work as a cue for
whether an identification is right (AUC 0.61; 48%, 62% and 68% right from
the lowest to the highest third of suitability). So the answer to Q1 is
yes, weakly: the maps carry habitat information another system can use,
but no more than its own distance to known records, and not beyond the
modelled area.
→ one paragraph; the design and every arm in S9.

---

## 4. The data resource

*A combined paper carries what a data descriptor would: what is deposited,
how it was checked, and how to use it. Technical validation is Results 3.2–3.5
plus E12.*

### 4.1 Data records (E12, E19)

Every deposited file, with its size, contents and licence, is listed in
Appendix S1: Section S11 (drafted 2026-10-25 from Zenodo's file lists).

- **Layers series** (Zenodo): the predictor rasters on the grid, with their
  sources. CC BY-SA 4.0 (WorldClim is share-alike). **Published:**
  doi:10.5281/zenodo.23463069 (concept doi:10.5281/zenodo.23463068), with
  Steve's approval, 2026-10-18: version draft-2026-09-30-df57c9d4, 11 files,
  0.14 GB. The frozen release's predictor stack has 69 bands in eight
  layers (counted from the deposited files and the manifest, layers key
  df57c9d4); the record's summary said 68 by mistake, corrected by a
  metadata-only edit.
- **Models series** (Zenodo, one version per archived release). **Published:**
  doi:10.5281/zenodo.23463939 (concept doi:10.5281/zenodo.23463938), the
  frozen release 20261013T191324Z-fa1b4198, 26 files, 13.24 GB, derived from
  the layers record. Its description says (metadata-only edit, 2026-10-21,
  Steve) that the published counts are after the 76-record exclusion and that
  most models were fitted on the pull before it. Per model the suitability
  raster, AOA dissimilarity raster, map image and metrics JSON (scores, null
  test, grade, importance, settings); combined maps and disagreement layers
  (77 taxa with two or more strong maps); full-extent rasters for strong
  models; per-taxon counts; record cells at 0.1°; state verdicts; the location
  prior. CC BY-SA 4.0. From 7 November 2026 (12:36 US Eastern; 17:36 UTC), the
  Atlas API and web app no longer carry a per-taxon fingerprint or a per-model
  seed. The 19 October 2026 version (doi:10.5281/zenodo.23463939) still holds
  them in taxa.json, release.json and the model scores; the version of 14
  November 2026 (20261013T191324Z-fa1b4198.20261108,
  doi:10.5281/zenodo.24214060) holds the same models without them.
- **Training records** (new; Steve, 2026-10-13): published for the paper's
  frozen release(s) only; the per-release lists of trained records that the
  nightly pipeline keeps stay private. The ids of every record that trained
  the frozen release, one row each, listed by the fitting job and pull that
  actually trained each model (R_main and the full-view refresh on the
  2026-10-12 pull before the exclusion list, the targeted job on that pull
  less 22 rows), not by the cleaned pull the manifest names: source
  (iNaturalist, Mushroom Observer, MyCoPortal, GenBank, MycoMap sequence);
  source id; taxon (the DNA name used); the approved sequence id where that
  sequence is public at source (its mycomap.org sequence page or GenBank
  accession); and the survey-site id, blank for records hidden, obscured or of
  unknown privacy at source. No coordinates and no cells. Each taxon's record
  set is its rows of (source, source id), which a reader can count against
  taxa.json, and the site id gives its site grouping; the table's integrity
  rests on the Zenodo checksum. (The pipeline's private per-release lists of
  trained records are a separate, unpublished file.) Each id resolves to its
  public source page, which shows what the source itself shows. **Privacy rule
  (Steve, 2026-10-13):** records whose location iNaturalist or Mushroom
  Observer hides, obscures or may hide (unknown privacy), as of the release's
  privacy list (13 October 2026), are left out of the frozen release's record
  cells and carry no survey-site membership in this table (833 records of
  unknown privacy in the frozen pull, 797 of them from Mushroom Observer;
  E16). The pull leaves out every iNaturalist record that iNaturalist reported
  as obscured, or placed coarser than 1 km (over 1,000 m), in the answer
  cached at the time of the pull. Records with no cached answer (36 in the frozen pull) were
  kept, and 3 records obscured after the pull remain in the frozen release.
  **Licence: CC0 1.0** (Steve, 2026-10-25); the rest of the models record
  stays CC BY-SA 4.0. Zenodo carries licences per record, not per file (its
  rights field takes several), so the new version lists both licences and its
  description and README name the files under CC0 (the training-record table).
- **Record cells.** The frozen release's 0.1° record cells and the Zenodo
  "collection-cells-0.1deg" bundle leave out those records. The live site has
  served that file since the fix was serving at 19:07 US Eastern on 5 November
  2026 (00:07 UTC on 6 November); before that it showed cells that still held
  them (Appendix S1: Section S10). The record cells follow each source's
  privacy as of the list the release used. A record a source obscures after
  that date stays in that version's cells. The version of 14 November 2026
  (doi:10.5281/zenodo.24214060) applies the sources' privacy as they gave it
  on 8 November 2026, and also leaves out Mushroom Observer records the source
  no longer holds. That removes 3 more records, all iNaturalist records whose
  location iNaturalist obscured after the release (the Mushroom Observer
  records were already on the list), leaving 130,463 in 101,329 cells
  (`2026-11-08-cells-now.md`).
- **Contributors** (Steve, 2026-10-13): one row per contributor with a name
  and record counts only. Names are as public at the source: the
  iNaturalist login, the Mushroom Observer user, the MyCoPortal collector,
  GenBank's own public submitter or author field, and, for MycoMap sequence
  records, the mycomap.org uploader. There are no record ids, species or
  places in it, so it cannot be joined to the training-record table to tie a
  person to a hidden-location record. Contributors may ask to be listed
  anonymously. [PENDING: the data, after the cutover, with the provenance
  table.]
- **Model lineage** (Steve, 2026-10-21): one row per model, with its
  algorithm, taxon, fitting job and the sha256 of the pull that fitted it
  (three pulls cover every model). Deposited with the training-record and
  contributor tables in one new version of the models record.
- **Code**: the repository at the release commit, with a Zenodo software
  DOI, and the container image digest.

### 4.2 Versions

The paper cites one frozen release by id and DOI: the finished release of the
full-view refresh of the cleaned October 2026 release (section 2.1: 76
erroneous records removed in two cleanings), after its finishing step:
**20261013T191324Z-fa1b4198**, archived as doi:10.5281/zenodo.23463939, with
its layers as doi:10.5281/zenodo.23463069. A second version of the models
record, 20261013T191324Z-fa1b4198.20261108 (doi:10.5281/zenodo.24214060, 14
November 2026), holds the same models with no per-taxon fingerprint or
per-model seed, and record cells under the sources' privacy as they gave it on
8 November 2026. The live atlas keeps rebuilding nightly once the nightly
resumes [CHECK: off at present]; every release stays in the content-addressed
store, and archived ones keep their Zenodo DOIs, so later maps never overwrite
the paper's.

### 4.3 Usage notes

*Draft, 2026-10-21.* Read the grade before the map. Only strong maps support a
claim about habitat; in the hindcast they were also the only grade to rank
later finds better than distance to known records, and mostly through finds
100 to 500 km away. A grade belongs to its release. A strong map whose
`null.auc_p` is 0.04 or 0.05 (3 or 4 of 99 nulls as good;
`/api/taxa/<name>/model`) sits at the line and may be weak in the next
release, so cite the release id with the grade. Weak maps, including the
moderate and indicative tiers, describe which ground near known records
resembles occupied ground, but they predict later finds no better than
distance does, and failed maps did worse. Suitability is a relative rank
within one taxon, fitted against other collectors' sites rather than true
absences: it is not a probability of occurrence and is not comparable between
taxa. Outside the area of applicability, hatched on every map, the model is
extrapolating, and nothing is drawn beyond a taxon's 500 km accessible area.
Maps of taxa with 3 to 19 sites are ensembles of small models and say little
on their own. Records whose location iNaturalist or Mushroom Observer hides,
obscures or may hide, as of the release's privacy list (13 October 2026), are
left out of the frozen release's record cells, and of the live site's since 5
November 2026 (19:07 US Eastern) (Appendix S1: Section S10). Cite a map by its
release id and the release's DOI; maps and rasters are CC BY-SA 4.0, so
derived maps carry the same licence. The site's data are also served by a
public, read-only API described in `/api/openapi.json` (taxa, a taxon's best
map and models, map images, region lists, the location prior and the Zenodo
downloads); full-resolution rasters need sign-in or a token, issued per
mycomap.org account. Anonymous use is limited to 300 requests a minute, 1,200
with a token and 6,000 with a bulk token. Problems with a map are reported
from the site's "Report a map problem" link, which opens an issue on the code
repository, or to info@mycomap.org. The endpoint list is in Appendix S1:
Section S10.

### 4.4 What it costs (E23)

[PENDING: from the ledger in `costs.md`. Cost and wall time of one full
rebuild (EC2 spot compute, storage added); a typical nightly incremental
run; the standing monthly cost (server, storage, transfer); the cost of each
analysis in this paper; and CPU seconds per model by learner and by number of
sites, so that other groups can plan an atlas of their own.] → one line in **Table 1**; the full ledger in S10.

---

## 5. Discussion

*Prose draft; E2, E6b, the grade counts and Q1 are written in
(2026-10-21). Paragraphs that rest on E1, E1c, E8 and E9 are fixed only once
their numbers are in.*

**The cost of an honest grade.** Most of the atlas's maps are not strong:
576 of 9,041 models, and 470 of 6,369 modelled taxa. The
standard test, rerun on a sample of the same models, would have passed
about 36% of them, and 84% of those it passes are not strong. Given the
shifted null's low power, those maps are not shown to beat collecting
rather than shown to be wrong. That gap is the point of the method rather
than a shortfall of the data. On simulated species collected the way MycoMap's
records are, the scattered null passed three quarters or more of species
that follow no habitat at all, and nearly every one with a hundred sites or
more; the shifted null passed about one in twenty, and its strong maps
placed records validated later on higher-ranked ground than weak or failed
maps, and than distance to known records. A strong
grade therefore says something a high AUC does not: that the map beats the
species' own pattern of collecting on ground it never saw. The price is
power. A strong grade caught 13–21% of simulated species that followed a
habitat strongly, more with more sites and fewer for broad habitats, and
none that followed it weakly. "Not strong" therefore means "not shown",
not "wrong", which is why weak and failed maps are published, faint and
labelled, rather than withheld. The two looser tiers within "weak" cleared
their registered bars against chance on later finds but did no better than
distance, and on simulated species they passed 17–20% (moderate) and
95–97% (indicative) of those with no habitat at all, so they are drawn as
weak maps and carry no claims.

**Why shifted nulls are strict.** A shifted copy of a species' records keeps
its clustering, and on a continent whose climate varies smoothly it often
lands on similar ground. That is the objection raised against structured
nulls in the bird–climate debate (Araújo et al. 2009; Peterson et al. 2009;
Beale et al. 2009), and our results bear it out: power fell steeply with
habitat breadth. On the real models, none of the 52 taxa
with 100 or more sites has a strong map: their best models score, on
average, below their own shifted nulls, although they rank held-out ground
well. A strong grade is thus hardest to earn for the most widespread and
best-collected fungi; that is a limit of the test, not evidence that they
lack habitat structure. The test is also least exact there: at 200 or more
sites nearly every shifted null is a best-effort placement, and Maxent's
false passes doubled, to 10.7%; since no real taxon with 100 or more sites
has a strong map, no published strong map rests on that band. The debate could not settle the question
because real species have no known truth. Simulated species collected at
real survey sites measure both error rates directly, and a reader can
choose a test by the error that matters to them: a scattered null that
passes most clustered species with no habitat signal, or a shifted null
that passes about one in twenty of them, slightly above the 5% we set in
advance, and misses most real ones.

**Recommendations for other automated atlases.** Any pipeline that fits
thousands of models to clustered occurrence data faces the same problem,
whatever its learners. We recommend five practices:

1. Grade each map against nulls that keep its own clustering and stay on
   surveyed ground.
2. Calibrate that grade on simulated species that inherit the real
   sampling, so that its false-pass rate and power are known.
3. Test the grade on records collected or validated after the maps were
   made, against distance to known records and not only against chance. In
   our hindcast a distance-only map placed 87% of later finds in its top
   half, so a bar at 50% cannot tell a habitat map from distance, and our
   weak maps, which clear it easily, did no better than distance.
4. Claim habitat only where a map beats distance; where it does not,
   present it as a weak map with that grade.
5. Report how many maps earn the grade, not only how many are drawn, with
   the smallest samples counted apart.

**For macrofungi.** Where a record's own name and its DNA name both exist,
mapping by one or the other made no detectable difference to how well the
maps predicted later finds, even scored against the DNA identity. Names
that are wrong for some records seem to blur a map less than one might
fear, at least at the scale of 5 km sites and 500 km reaches. What DNA
labelling adds is reach: half the modelled taxa, and 45% of those with a
strong map, have no formal name; they are sequence clusters that can be mapped as soon as
they have enough sites, and only under a DNA label. Community sequencing is
therefore what extends the atlas: each new site moves a taxon toward its
first map or toward a strong one. Host trees ranked [PENDING E8] for
ectomycorrhizal fungi and climate for the rest, consistent with the
partner-dependence of mycorrhizal fruiting.

**Limits.** The maps describe habitat suitability, not occurrence, and are
fitted to presences against other collectors' sites, not to true absences,
which MycoMap's own soil sequencing and published metabarcoding data could
supply [PENDING E4]. Host-tree layers stop at the two national inventories, so
Alaska, Hawaii, Puerto Rico and Mexico have climate and soil but no trees; the
climate is a 1970–2000 average; provisional names can be re-clustered. Each
grade comes from one spatial fold split and one null test at α = 0.05, with no
correction across models or releases. Between two nightly releases, 6.3% of
refitted models crossed the strong line, about 40% of them by the null test's
own chance (Section 3.8), and the frozen release's grades carry the same
sensitivity. The hindcast reads today's validation state, names and
coordinates for pre-cutoff records, and the design was chosen on data that
include later records [PENDING: the rebuild lane's list]. Most of the
hindcast's later finds were collected before the cutoff and validated
afterwards, so the hindcast mostly tests the maps on a validation backlog; too
few finds were both collected and validated after the cutoff to test strong
maps on them, which is what the prospective test (E3) is for. Seventy-six
erroneous records were removed by an exclusion list rather than a new pull,
which would have moved the validation cutoff, so other models' backgrounds
still include their sites (under 0.06% of records); and the frozen pull's
naming read some sequences it should have skipped (about 527 records named
only by them and 2,287 left out when counted on 2026-10-13; 268 such records
when recounted on 2026-10-30), corrected from the next release on (Appendix
S1: Section S2). The pull also lost 21 validated records (20 from Mushroom
Observer, 1 from MyCoPortal) to a check for obscured iNaturalist coordinates
that matched by observation number alone, and the hindcast's training set held
at most four of its 124,955 records that were in fact validated after the
cutoff, through a similar mix-up of first-validation dates; two of them
trained models, one of which (*Sparassis spathulata*, 15 sites) is refitted
without it, and all four are kept out of the scored test finds (both bugs
fixed for later pulls). Some finds appear twice, posted to both iNaturalist
and Mushroom Observer: at least about 1,630 such pairs have both records in
the training data. For the 91% whose two points lie within 5 km, site thinning
counts the find once and only the effort predictor is slightly inflated; about
146 pairs, in 132 taxa (39 with 3–19 sites), lie further apart and may give
their taxon a second detection site. In 131 of them the far copy is a Mushroom
Observer record whose own coordinates Atlas could not check, so it kept
mycomap.org's point, often a named place's centre: 797 of the frozen pull's
5,035 Mushroom Observer records were placed that way, and when their answers
were later fetched, the 560 that turned out to have a GPS point moved a median
of 1.4 km (130 of them over 5 km). A further 1,936 are placed at a named
place's centre by design; they alone provide 1.3% of survey sites, and without
them 36 modelled taxa would fall below 3 sites. Fetching the answers cuts the
far pairs to 20 for the next pull (Appendix S1: Section S2). Fits are
deterministic within a processor family but not quite across families: about
0.4% of grades (95% interval 0.0–1.2%) would change on the other family, all
among full-design models, because a few taxa's variogram-estimated spatial
blocks differ between families, by up to 240 km; that is the only cross-family
effect found. The shifted null's false-pass rate was 5–6% overall, not the 5%
or less we registered, and about 11% for Maxent at 200 or more sites. One
plant record also stayed in the frozen pull after the two cleanings (a single
site, no model of its own; Appendix S1: Section S2). The maps can only be as
good as where people collect and sequence.

**Where habitat adds over distance.** Near known records, distance alone
ranked later finds as well as a strong map or better; the strong maps'
advantage came from finds 100 to 500 km away (Section 3.4). That is where a
habitat model should help, since it can say that unvisited ground resembles
occupied ground, and it is also where finds are fewest, which is why the
gain at new places has an interval that reaches zero. A map's use near
known records is therefore not prediction but description, of which
nearby ground is suitable; its predictive value lies at a distance, inside
the area of applicability.

**The question asked of MycoMap Vision.** Used as a photo-identification
model's place signal, the maps helped a little on their own but no more
than a simple distance to known DNA records, and the continent-wide
projection did not hold beyond 500 km (Q1; Section 3.9 and
`docs/experiments/2026-10-18-q1-atlas-arms.md`). The likeliest reasons are
coverage (under a tenth of identifications concern a strongly mapped
species) and that a habitat map and a distance kernel are built from the
same records; their one distinct use was as a cue to whether an answer is
right, which MycoMap is now designing for validators.

**What comes next.** Metabarcoding samples as an independent
presence–absence test and in integrated models; 1 km releases; projections
under future climates; and survey guidance that sends collectors where a
map is least certain and a find would most change it.

---

## 6. Title-page and back-matter statements

- **Open Research statement** (title page; draft for submission, ESA options 3
  and 6): "Novel code (the MycoMap Atlas R package, API and pipeline,
  GPL-3.0-or-later) is available at
  https://github.com/BiodiverseLabs/mycomap-atlas and will be archived on
  Zenodo with a DOI for the release commit upon acceptance. Data are provided
  on Zenodo: the environmental layers (doi:10.5281/zenodo.23463069), and every
  model of the frozen release (current version doi:10.5281/zenodo.24214060, 14
  November 2026; first version doi:10.5281/zenodo.23463939, 19 October 2026;
  suitability and area-of-applicability rasters, metrics, grades), and the
  table of training records with their iNaturalist, Mushroom Observer,
  MyCoPortal and GenBank identifiers. Record coordinates are those published
  by each source; records whose location iNaturalist or Mushroom Observer
  hides, obscures or may hide are left out of the record cells, as of the
  release's privacy list (13 October 2026) in the first version and as the
  sources gave it on 8 November 2026 in the current one, which also leaves out
  Mushroom Observer records the source no longer holds." [PENDING: DOIs; data
  citations for WorldClim, SoilGrids, ESA WorldCover, BIGMAP, the Canadian
  NFI, NALCMS, Copernicus and FungalTraits; query details for the mycomap.org
  pull, Appendix S1: Section S2.]
- **Acknowledgments** (one paragraph): collectors, validators, the
  sequencing network, data providers [PENDING: Steve to choose; proposal
  below, after community-science practice], and the AI disclosure: "Much of
  the pipeline's code and the first drafts of this manuscript were written
  with an AI assistant (Claude, Anthropic; model versions in Appendix S1)
  under the author's direction; the author reviewed all code and text and is
  responsible for them." The same disclosure goes in Methods 2.6 and on the
  submission form.
- **Author Contributions:** sole author.
- **Conflict of Interest statement** (required): "The author declares no
  conflict of interest." (Steve, 2026-10-13.)

**Crediting contributors (adopted, Steve 2026-10-13).** The journal does not allow
group authors, so contributors are credited three ways, as large
community-science papers do:

1. *Acknowledgments*, collectively: the collectors and observers on
   iNaturalist, Mushroom Observer and MyCoPortal's herbaria; MycoMap's
   validators; the sequencing network's labs. Name individually only the few
   people who did substantial work beyond contributing records (for example
   project leaders, lab leads, the most active validators), with their
   permission.
2. *Every collector credited in the data*: a contributor table on Zenodo
   (shape and opt-out in section 4.1)
   beside the training-record table (observer name or username as given at
   the source, and record counts), derived from the record ids. Names are
   already public at each source; the source-privacy rule still applies to
   locations.
3. *Source citations*: iNaturalist, Mushroom Observer, MyCoPortal and
   GenBank as data sources in the References; and, if practical, a GBIF
   derived-dataset DOI for the iNaturalist and Mushroom Observer records used,
   so their GBIF datasets count this paper as a use (iNaturalist asks large
   studies to cite a GBIF DOI).

---

## Main text and supplement (Steve, 2026-10-13)

The main text stays short and carries only the claims and the evidence that
decides them; everything else goes to one Appendix S1 with sections (the
journal's preference). Data tables go to Zenodo, never the appendix.

**Budget for the main text:** about 5,500 words (abstract ≤ 350;
Introduction ~800; Methods ~1,800; Results ~1,400; data and reuse ~300;
Discussion ~900), about 55 references, four figures and two tables. In the
journal's layout (double-spaced, 12 pt, references, tables, captions and
figures all counted) that is about 41 pages, just over the Method type's
40-page minimum; if it falls short, a fifth figure comes back from the
appendix rather than words being added.

| Section | Stays in the main text | Moves to Appendix S1 |
|---|---|---|
| 1 Introduction | the problem, the gap, C1–C4 and Q1 in a paragraph | — |
| 2.1 Records | DNA-defined taxa, validation in two sentences, the eligibility rule in one paragraph | S2: validation provenance, every rule with counts, the data errors and exclusion list, query details, contributors |
| 2.2 Predictors, sites, models | two paragraphs: layers by group, target-group survey sites, the learners and nested spatial CV | S3: the 69 predictors, pruning and host allowance, layer sweeps, importance (E8); S4: model settings, tuning grids, small-site ensembles, thresholds |
| 2.3–2.4 Null test and calibration | in full: the shift null, the grade, the simulated-species design | S5: generator details, every cell, effort arms (E14), the earlier study (E1b) |
| 2.5 Independent tests and baselines | in full but brief: hindcast, tracker, scores, baselines | S6: every split; S7: baseline details |
| 2.6 Releases and reproducibility | three sentences | S10: release format, tolerances, rerun (E12), stability (E11), cost and time (E23) |
| 2.7 / 3.9 Q1 | one paragraph each | S9: the registered design, every arm, projection validity |
| 3 Results | calibration (C1), the atlas by grade (C4), independent tests against baselines (C2), sequence names (C3, one paragraph) | S5–S10 |
| 4 Data and reuse | one paragraph: what is deposited, the frozen release, licences, one line of cost | S11: the deposit table and usage notes; S10: the cost table |
| 5 Discussion | grades and power, implications for automated SDM, fungi, limits | — |

**Main display items**

| # | Content | Claim | Source |
|---|---|---|---|
| Figure 1 | How a map is graded: pipeline in one strip, with scattered vs shifted nulls drawn on one species | C1, C4 | schematic |
| Figure 2 | Null calibration: false-pass rate and power by design and number of sites (power curve by breadth and signal strength as small panels); inset: the share of real maps a standard test calls good that are not strong (E1c) | C1 | E1, E1c |
| Figure 3 | Independent tests: where later finds fall on strong, weak and failed maps, against the distance-only and default-Maxent baselines; new vs known places | C2 | E2, E3, E6a/b |
| Figure 4 | Example maps across grades (strong ectomycorrhizal, strong saprotroph, weak, small-site), with applicability hatching | C2, C4 | frozen release |
| Table 1 (draft: `tables.md`) | The atlas at a glance: records, taxa (share provisional), maps by grade and learner, cost and wall time of one rebuild and per month | C3, C4 | E16, E23 |
| Table 2 (draft: `tables.md`) | Each claim, its test, its criterion and the result | all | — |

**Appendix S1 sections**

| Section | Content | Evidence |
|---|---|---|
| S1 | ODMAP protocol | E17 |
| S2 | Records and data quality: eligibility with counts, validation provenance, coordinate rules, data errors and the exclusion list, query details, contributor table | E16, E19 |
| S3 | Predictors, selection, layer sweeps, variable importance by guild | E8 |
| S4 | Models: settings, tuning, small-site ensembles, area of applicability, thresholds and verdicts; strong share by sites and spread (Figure S1) | E18 |
| S5 | Null-test calibration in full; effort handling; the earlier study; the standard test on real models | E1, E1b, E1c, E14 |
| S6 | Independent tests in full: every split (distance, applicability, learner, site band), combined maps, the tracker | E2, E3, E10, E15 |
| S7 | Baselines: default-practice Maxent, distance-only, morphology-named models | E6a, E6b, E6c |
| S8 | Sequence names vs record names; sensitivity to sites, validation level, coordinate precision, old records | E9, E7 |
| S9 | Q1: MycoMap Vision's place signal, the registered design and every arm | E21, E22 |
| S10 | Releases, reproducibility, stability across nightly releases, cost and time | E11, E12, E23 |
| S11 | Data records and usage notes | E19, E20 |

Moved out of the main text from the earlier plan: the records map and
site-count figure, the predictor table, the sequence-name figure, the
drivers figure, the Q1 figure, the models-by-grade table (folded into
Table 1) and the cost table (a line in Table 1, full in S10). Maps in
figures need latitude and longitude, a north arrow, a scale bar and a
border.

---

## Appendix A. Evidence plan

IDs here are the Atlas paper's; cite them elsewhere as "Atlas E<n>" (the
Vision paper has its own E-numbers). What a reviewer in species distribution
modelling and in mycology will expect, what exists, and what is to run. Priority: **P1** a core claim
depends on it, or reviewers will certainly ask; **P2** strengthens a claim or
answers a likely question; **P3** supplementary. Costs are estimates to be
confirmed by the rebuild lane; EC2 spot runs at roughly $0.05 per CPU-hour.
Steve set the compute budget on 2026-10-13: run each analysis at the size
its claim needs, not the cheapest ("$100 is no problem" for E1, E6 and E9).
A separate experiments session builds the study code (E1 knobs, E1c rescan,
E6b, E9 arm, E6a) from the pre-registrations and plans in
`docs/experiments/`, reviewed by the rebuild lane. Every analysis runs on the frozen release
and its pull, and gets an entry in
the experiment registry (`docs/experiments/`, one file per run: question,
data, command, result, release, commit).

| ID | Analysis | Claim | Exists? | Data / method | Cost / time | Priority |
|---|---|---|---|---|---|---|
| E16 | Records, taxa, sites, provisional share, sampling bias, validation lag | C3, C4 | Partly (counts in memory and Methods page) | Frozen pull + release index; read-only | 1–2 days, no compute | P1 |
| E1b | Re-read the existing null study by site band | C1 | **Done 2026-10-13** (`docs/experiments/2026-10-13-null-calibration-by-band.md`): see 3.2 | 2026-10-06 virtual-species results file | read-only | P1 |
| E1 | **Done 2026-10-29: C1 not supported as registered** (shift false pass 5.8% [4.3, 7.6] Maxent, 4.9% [3.6, 6.6] RF; scatter 75–82%; H1b–e hold; H1f fails by separation; Results 3.2). **Pre-registered** (`docs/experiments/2026-10-13-prereg-e1-null-calibration.md`, amended 2026-10-13 before launch). Null calibration rerun: false pass and power by design × site band × habitat breadth × signal strength × learner (Maxent, RF, ESM), so power is a curve; map-to-truth ρ by grade | C1, C2 | Pre-freeze: 99 species, Maxent, 3 designs; power flat with sites (E1b) | `study-virtual` on the frozen pull and layers. Full models: habitat 5 site bands × 2 breadths × 2 signal strengths × 60 = 1,200, geography 5 bands × 2 centre counts × 80 = 800; Maxent and RF; scatter and shift ×99, stop at 5. ESM: 3 bands × (habitat 2 strengths × 80 + geography 120) = 840. Effort arms (E14) on the same species. Sizes doubled 2026-10-13 after the calibration pilot (`2026-10-13-e1-cost-pilot.md`) | est. 540–920 CPU-h ($27–46), pilot-scaled (`2026-10-13-e1-cost-pilot.md`), with an allowance for 200+ sites | P1 |
| E1c | **Done: run 2026-10-25, read 2026-11-04**: of models passing the standard test, 84.2% [82.2, 85.9] are not strong; the test passes 35.7% of models (Results 3.3, S5). Plan: (`docs/experiments/2026-10-13-plan-e1c-standard-test-real-models.md`). Real models: share of the frozen release's maps that pass the standard test (19 scattered nulls, the old production design) but not the shift test | C1 | Shift results exist for every model of the frozen release; scatter does not | Scatter ×19 on a sample stratified by learner × site band × grade (~50 per cell, ~1,000 models); report the share with a CI, weighted to the release | est. 100–200 CPU-h ($5–10), ~1 day code | P1 |
| E1d | **Done (declared deviation) 2026-11-21**: the candidate pooled near-line test (5 fold splits, up to 199 nulls near the line) on E1's 1,160 geography species, seed 1. False passes: Maxent 6.5% (E1 5.8%), random forest 6.6% (4.9%), ESM 1.7% (1.7%); 12.6% and 11.2% at 200+ sites. Held (Steve, 2026-11-21): size-corrected cut-off to be registered and checked on seed 2 before adoption (`docs/experiments/2026-11-21-null-rule-calibration.md`). Power not measured. Erratum (E1e entry): 3 learner-species of seed 1 went unscored, not 2 (2 left untested by the procedure, 1 Maxent fit failure); the 798/799 tables stand | C1, C4 | Seed 1 only; power and grade stability under the candidate not measured | E1's pull, layers and virtual species, read-only; two study runs | ≈ USD 55 (two runs) | P1 |
| E1e | **Pre-registered 2026-11-22, before seed 2 ran** (`docs/experiments/2026-11-22-large-taxon-rule-seed2.md`): at 200+ sites the pooled test draws up to 199 nulls, stops at 3 and passes at p ≤ 0.015 (k ≤ 2); below 200 sites unchanged. The count was chosen on seed 1 (selection data, not confirmation). Success: for Maxent and random forest, the Wilson 95% interval of the geography false-pass rate includes 5%, over all bands and at 200+. Power at 200+ reported without a criterion. Amended 2026-11-23 before the run: a result wholly below 5% counts as conservative (`docs/experiments/2026-11-23-large-taxon-rule-seed2-addendum.md`); seed 2 stopped at its 5 h deadline on 2026-11-23 with 1,378 of 1,400 species saved, and no result was read. One resumed attempt, set down before it runs (`docs/experiments/2026-11-23-large-taxon-rule-seed2-resume-note.md`; Steve, 2026-11-23): same job, image and arguments, 8 on-demand r7i.2xlarge, a cap of 20 h (18 h at the least, if the nightly runs late), launched after the 11/24 nightly; read once, with reader v3 (`calibration/read_seed2_v3.py`); amended before launch (`docs/experiments/2026-11-24-large-taxon-rule-seed2-resume-addendum.md`; Steve, 2026-11-24): the 11/25 nightly skipped once, so the attempt runs its full 20 h, untrimmed | C1, C4 | Seed 1 chose the count; seed 2 not yet read (stopped at its deadline; one resumed attempt) | Seed 2 of E1's layout: 1,160 geography species and 240 habitat species at 200+; frozen release read-only | ≤ USD 40 (first attempt, spot cap) + ≤ USD 84.67 (resumed attempt, on-demand); Steve | P1 |
| E2 | **Done 2026-10-19, C2 supported** (study-20261019T181851Z-35fc3d63; H2a 0.914 [0.886, 0.942], H2b 0.131 [0.090, 0.172], H2c 0.785 [0.763, 0.806]; tiers H2d–f hold; Results 3.4). **Pre-registered** (`docs/experiments/2026-10-13-prereg-e2-hindcast.md`). Hindcast: full graded job on records first validated ≤ 2026-08-17; score later finds by grade, new vs known places | C2 | **Approved 2026-10-13**: Vision's training run becomes this full graded job (nulls on, private never-promotable release); code ~1–1.5 days in the rebuild lane, after the full-view refresh | Cutoff-filtered pull; test set = first green > cutoff (optionally observed > cutoff); undated records dated or excluded, with a count | ~250–500 CPU-h ($10–25), runs after the cutover on Steve's go | P1 |
| E3 | Prospective tracker by grade. **Registered 2026-10-21** (Steve): one read-out on the frozen release of finds first validated 2026-10-14 to 2026-12-15 (all unseen by it); read-out about 2026-12-16 | C2 | Built; ships at the rebuild cutover; backfill from 2026-10-03 | Daily scoring of new finds on the live release | ~0 compute; needs months of finds (3–6) | P1 (clock starts at cutover) |
| E9 | **Redesigned 2026-10-25 (Steve): paired hindcast of both labellings, scored on E2's later finds** (see Path 7); earlier plan below, superseded. **Planned** (`docs/experiments/2026-10-13-plan-e9-record-names.md`); the refit runs as a private job (`plan-job --record-names`, on feat/hindcast ba03e73), the experiments lane builds only the comparison. Sequence names vs record names: refit affected taxa both ways | C3 | Counts yes (4,878 records with a different species or genus; ~1,435 taxa with ≥10 localities change) [pre-freeze]; refits no | Production (sequence names) is the frozen release; refit every taxon whose record set differs under record names (full graded fits, all learners); map Spearman and Schoener's D, grade changes, E2/E3 skill | est. 150–300 CPU-h ($8–15), 2–3 days | P1 |
| E6a | **Done 2026-10-26** (fits, scoring and the paired re-score; descriptive and exploratory; Results 3.5, S7). Plan: (`docs/experiments/2026-10-13-plan-e6a-default-maxent.md`). Default-practice Maxent on the hindcast pull (maxnet default.features, regmult 1, 10,000 uniform background points over the accessible area, random 5-fold CV, 19 uniform nulls as commonly run) | C1, C2 | No | New study arm over every taxon with ≥20 sites; its own CV score and pass rate vs its score on E2/E3 finds | est. 230–300 CPU-h ($12–15), from the cost pilot (`2026-10-13-e6a-cost-pilot.md`) | P1 |
| E6b | **Done 2026-10-21** (study-20261020T232528Z-05216058): H6b holds, +0.0435 [0.0147, 0.0755], top-half share only; new places [0, 0.0996] not; moderate and indicative do not beat the kernel; advantage from 100–500 km finds (Results 3.4). **Pre-registered** (`docs/experiments/2026-10-13-prereg-e6b-distance-baseline.md`). Spatial-only baseline (distance to known sites), paired with each model on its own AOA cells. **Runs first after E2**, because its result shapes C2's wording | C2 | No (shift nulls are related but not a baseline) | Kernel/distance model on the hindcast's training sites; scored on the E2 finds with the E2 metrics | small compute, ~2 days code | P1 |
| E12 | **Done 2026-10-21** (block step: all 5 cross-family differences have a changed block, 0/277 same-block differ; plan-e12 095a899): gate 2 passed (bit-identical within a processor family; the refresh's three Maxent flips are the family); a1 and the rerun of a2 match the release on 507/507; a2's first run found the glmnet-settings leak into ensembles, fixed (Atlas 5b58f30), released maps unaffected by construction (separate worker pools per learner; surviving shard logs; a1 = release on 507/507); the variogram block depends on the family (35 of the 1,144 hindcast taxa fitted on r7a; up to 240 km); arm b (r7a) done 2026-10-21: 502/507 identical, 505/507 same grade (one failed → weak, one weak → strong), the 5 that differ all full models at 20–49 sites among E6b's 35 block-flip taxa; weighted to the release: identical 98.45%, grade changes 0.43% [0.00%, 1.24%], κ 0.9895; ESM 0%, full models 4.67% (3f86472); the block-only step (r7i 282/282 blocks as the release; r7a 277/282) puts all 5 differences, and both grade changes, on a changed block. Plan: `docs/experiments/2026-10-13-plan-e12-grade-stability.md`. Reproducibility and GRADE STABILITY: step 0, read-only scores of the 576 refreshed models vs release; gated on a same-machine test of the two taxa; then full graded refits of ~600–900 stratified models on r7i twice (second with a different shard split and order), on r7a once, plus the release itself, measuring grade agreement (κ), setting flips, |Δ| AUC/Boyce/p/strength and map tolerance. First evidence: 3 of 576 strong Maxent models changed setting on refit, 2 with every candidate's CV score moving; mechanism unknown. Gate: per-model machine records (feat/result-machine); Zenodo DOIs for layers, models, code | C4 | Machinery yes (fingerprints, pinned image, content-addressed store, refit tolerance checks, shard records name instance/CPU/BLAS); demo no; layers deposit held | Fresh workers; stratified sample; both families | cost from R_main's recorded seconds × 3 (step 0; first guess 30–60 CPU-h likely low) | **P1, raised**: a grade that changes with the machine weakens C4 |
| E17 | ODMAP protocol (`docs/paper/appendix-s1-odmap.md`) | all | **Draft 2026-10-13**; final check against the frozen release | Writing from Methods + code | 1–2 days | P1 |
| E4 | Presence–absence test: GlobalFungi + MycoMap soil cores, by UNITE species hypothesis | C2 | No | Feasibility first: how many Atlas taxa map 1:1 to an SH with enough North American samples | Feasibility 2–3 days; full 1–2 weeks; small compute | P1 feasibility, P2 full |
| E6c | Morphology-named GBIF Maxent for formally named species, scored on DNA-defined finds | C3 | No | GBIF download with DOI; name matching; same pipeline | ~100 CPU-h, ~1 week | P2 |
| E7 | Sensitivity: (a) site count (thinning study), (b) validation level (automatic-only verdicts excluded, −11%; manual verdicts only; ≥ 2 projects; no rejection anywhere; needs per-record validation provenance joined to the frozen pull), (c) coordinate precision (1 vs 5 km; MO/MyCoPortal rules), (d) pre-1980 records | C2, C4 | (a) pre-freeze, 118 taxa, old nulls; (b–d) no | Paired arms on a stratified ~150-taxon panel; skill, map correlation, grade changes | ~20–40 CPU-h per arm, ~1 week | P2 |
| E8 | Variable and layer importance by guild | secondary | Yes in every model's metrics; layer sweeps pre-freeze | Aggregate over strong maps from the release | ~1 day, read-only | P2 |
| E10 | AOA and extrapolation: share of reach inside AOA; finds inside vs outside | C2 | Partly (per-model applicability; tracker counts outside-AOA finds) | Release + E2/E3 | ~1 day | P2 |
| E11 | **Done (descriptive, exploratory) 2026-11-19**, one release pair (42873a81 → 7f37e0fd): 136 of 2,174 refitted models crossed the strong line; map rank correlation not measured (`docs/experiments/2026-11-19-e11-grade-stability.md`). Stability across nightly releases | C4 | No; releases are kept indefinitely | Per-taxon rank correlation and grade flips vs new records | ~2 days code, ≥4 weeks of nightlies | P2 |
| E14 | Effort handling on virtual species | methods | Pre-freeze, 198 species | Rerun inside E1 | inside E1 | P2 |
| E15 | Combined map vs its members on independent finds | C2 | No | From E2/E3 | hours, after E2 | P2 |
| E18 | Small-site maps: grades and power at 3–19 sites (ESM alone there; ESM also runs at 20–49 beside Maxent and RF) | secondary | Pre-freeze (thinning study; first-build pass rates) | Inside E1 + E7a | inside E1 | P2 |
| E5 | Expert and checklist comparison: state verdicts vs independent checklists; expert ranges for ~20 well-known taxa | C2 | No | Curated panel; expert time | 1–2 weeks, mostly expert time | P3 (P2 if a reviewer-friendly panel exists) |
| E6d | biomod2-style default ensemble | C2 | No | Same sites | ~1 week | P3 |
| E13 | Block-size check (kNNDM-style distance matching) | methods | Pre-freeze, 153 taxa | Rerun `study-blocks` | ~10 CPU-h | P3 |

**Order:** see the Path section below.

| ID | Also needed for a combined paper | Priority |
|---|---|---|
| E19 | Training-record table for the frozen release, per fitting job and its pull; deposited in ONE new models-record version with the E20 contributor table and the model lineage table (algorithm, taxon, fitting job, pull sha256; Steve, 2026-10-21) (what actually trained each model; three pulls stand behind fa1b4198, S10) (source, source id, taxon, public sequence id, survey-site id blank where the source hides the location; no coordinates or cells) and its Zenodo record; built after the frozen release | P1 |
| E20 | Data-records table and usage notes (section 4) | P1 |
| E24 | **E2 half done**: both tiers clear their chance bars on later finds but not the distance kernel, so they carry no claims and are drawn as weak (Steve, 2026-10-20, chosen after E6b and reported as such); E1 half pending. Looser map tiers (moderate, indicative) judged on simulated species (E1) and later finds (E2), pre-specified with the thresholds Steve's choice will be read against (`docs/experiments/2026-10-13-plan-map-tiers.md`; Steve, 2026-10-13: "some form of map for most species") | P1 |
| E23 | Cost and time ledger (`costs.md`): per run, CPU-hours, billed instance-hours, instance types, wall time, compute USD, storage added; standing monthly costs (Steve, 2026-10-13) | P1 |

| ID | Pre-declared question Q1 | Exists? | Data / method | Cost / time | Priority |
|---|---|---|---|---|---|
| E21 | Vision place-signal arms: P2c primary; P2c-u, P2a/b, P2d, P3, P4, P5 secondary; P6 control | Design pre-declared 2026-10-12; Vision v1 cut 2026-10-12; needs the hindcast release (E2), its continent-wide projection of strong maps and the trust signals | Vision v1 val; run on the Vision side (Vision coordinator) | Atlas side inside E2; Vision side CPU hours | P1 (Steve, 2026-10-13) |
| E22 | Projection validity (H): Boyce and share ≥ 50 for val finds 500+ km from training records, inside/outside AOA | Pre-declared | Same run | inside E21 | P1 |

---

## Appendix B. Venue and scope

Facts read on each journal's own pages on 2026-10-12 and 2026-10-13
(metrics: each journal's metrics page, 2025 figures). "nc" = not confirmed.
**Decided 2026-10-13 (Steve): Ecological Monographs, Method, "for now".**
Fallback: (b) below. Licence stays CC BY-SA 4.0 (Steve), so Ecography, GEB
and Scientific Data stay closed.

### Scope, two ways

- **(a) One combined methods and data paper** (Steve's choice, 2026-10-13).
  It needs, beyond the methods and results: a data-records section (every
  deposited file with DOI, format, licence: section 4.1), technical validation
  (the null calibration, hindcast, tracker and reproducibility rerun:
  Results 3.2–3.5 and E12), usage notes (4.3) and a versioned archive (the
  frozen release on Zenodo, 4.2). All four are in the outline now. Length is
  ~7,000–9,000 words, 9 figures and 4 tables, so it needs a journal without a
  tight cap.
- **(b) A methods paper plus a companion data descriptor.** Methods in MEE
  (C1, C2, Q1); the descriptor cites the same frozen release. The usual
  descriptor journals require CC0 or CC BY data (Scientific Data, with an
  exception for share-alike forced by inputs; GigaScience CC0), which
  conflicts with the CC BY-SA maps. Two reviews, two fees, more total work.

**Recommendation: (a), in Ecological Monographs (Method).** It is the one
journal where the combined paper fits without cutting. It has no data-licence
conflict, and it published the presence-only SDM benchmark this paper
extends (Valavi et al. 2022, doi:10.1002/ecm.1486). Keep (b) as the fallback
if the presubmission inquiry is declined.

### Top five for the combined paper

| Rank | Journal (type) | Words / display items | Data and code | AI declaration | Preprint | Access, cost | JIF; median days to first decision / acceptance | Comparable recent papers |
|---|---|---|---|---|---|---|---|---|
| 1 | **Ecological Monographs** (Method; presubmission inquiry encouraged) | ≥ 40 manuscript pages, no maximum; abstract ≤ 350; no figure or reference caps | ESA Open Research: data and new code in a permanent public repository at acceptance; no licence rule (ESA's Dryad is CC0, so maps go on Zenodo) | tool and use in the relevant section, Acknowledgments and submission form | original submission only | hybrid; $75 per typeset page on the subscription route (ESA member grants up to 21 pages/yr); OA price nc | 9.0; 19 / 242 | Valavi et al. 2022 presence-only SDM benchmark (10.1002/ecm.1486); cross-validation for model selection review 2023 (10.1002/ecm.1557) |
| 2 | **Methods in Ecology and Evolution** (Research Article, or Workflow) | 7,000–8,000 words **including** references, captions, statements; no display cap | public archive, every result recreatable; anonymised at submission; no licence rule | Methods, tool name and version; annotate AI-written code | allowed | gold OA $3,500 (Workflow $2,600) | 5.7; 15 / 148 | Ridder et al. 2024 shift-&-rotate nulls (10.1111/2041-210X.14443); Meyer & Pebesma 2021 AOA (10.1111/2041-210X.13650); ENMeval 2.0 (10.1111/2041-210X.13628) |
| 3 | **Diversity and Distributions** (Method or Data paper) | 6,000 words excluding abstract, references, captions, tables; long tables online | mandatory, no embargo; code mandatory for new methods; no licence rule | Methods or Acknowledgements | allowed | gold OA $4,150 (waiver if unfunded) | 4.2; 11 / 226 | eBird community-science SDM guidelines 2021 (10.1111/ddi.13271); threshold selection 2025 (10.1111/ddi.70019). Needs a conservation-implications section |
| 4 | **Ecological Applications** (Article) | ≤ 60 manuscript pages | as Ecological Monographs | as Ecological Monographs | as Ecological Monographs | hybrid, $75/page | 4.6; 35 / 218 | Fink et al. 2020 eBird full-annual-cycle distributions (10.1002/eap.2056) |
| 5 | **Fungal Diversity** (Research Article or Data Paper; BioAcademic Press since 2026) | no word limit | GenBank/TreeBASE rules; no licence or code rule | mandatory statement: tool, version, purpose | allowed | gold OA CC BY, $3,200 up to 60 pages (Data Paper $1,600) | 24.8; 29 days (pre-2026) / nc | Global Soil Mycobiome dataset 2021 (10.1007/s13225-021-00493-7); global polypore distribution 2026 (10.65390/fdiv.2026.136002). Taxonomy-heavy scope; SDM review would be weaker |

One-line reasons: (1) fits the whole paper and has published the closest
benchmark; (2) the core methods audience and the shift-&-rotate paper's home,
but the cap forces most of the data, C3, C4 and Q1 into supplements; (3) has a
data-paper type and no licence rule, but adds a conservation section; (4)
room and an applied angle, slowest first decision; (5) mycology readers and
high JIF, weak SDM fit.

**Excluded for the licence conflict** (data must be CC0 or CC BY, or no
stricter than CC BY): Ecography (5,000 words, 6 display items), Global Ecology
and Biogeography, Scientific Data, GigaScience. Nature Ecology & Evolution
(3,500-word Article, $12,850 OA or free subscription) is a long shot that
would need the paper restructured around C1. Global Change Biology's scope
needs an environmental-change focus. Mycologia (checked 2026-10-08): no word
limit found, AI declaration required, OA $3,940.

---

## Path

**Re-planned 2026-10-25 (Steve, after an independent review of Atlas and
the paper).** Presubmission inquiry mid-December 2026, after E1; a complete
internal draft with figures in January 2027; submission late February 2027
with E3's read-out included; the revision adds E11 (stability across
nightly releases). The nightly is planned to resume in November 2026 under
v1 rules (the first run slipped past 11/4 on an uncalibrated QA limit), with inclusion v2 later as its own lineage. E9 is on hold while
the method lane assesses a paired, same-job hindcast design.

**Paused and resumed 2026-10-18 (Steve).** Vision's curation fixes go to
a later v2; the v1 cutoff of 2026-08-17 holds, so the hindcast (E2, also
Vision's training run) proceeds exactly as pre-registered. Its dry run from
the frozen release keeps 124,955 of 133,235 records, none undated. Launch on
Steve's direct go through the operations lane.

Set 2026-10-13 with the Atlas coordinator after Steve's revision. Every launch
gets Steve's direct go through the operations lane; every run gets a
`docs/experiments` entry, pre-registered where there is a hypothesis.

| # | Item | Gate | Target |
|---|---|---|---|
| 0 | Rebuild cutover: **done** 2026-10-13 23:03 UTC (atlas.mycomap.org serves 20261013T191324Z-fa1b4198, image bc2a7a5, shift grading; the full-view toggle is off on the site by Steve's choice, the full-extent rasters are in the release). E3 is a registered read-out on the frozen release (row 3c) | Steve's go | done |
| 1 | Full-view refresh → **frozen release**: **done**, 20261013T191324Z-fa1b4198 (2026-10-13); then the Zenodo re-archive (layers, models, training records, contributors) | Steve's go, after the cutover | October 2026 |
| 2 | **E2 hindcast** (also Vision's training run; Q1's Atlas input) | **done**: run 2026-10-18 (priv-20261018T171648Z-9e3ab153), scored 2026-10-19 in one run with the *Sparassis spathulata* refit (study-20261019T181851Z-35fc3d63); C2 supported | done |
| 2b | **E12 first step** and same-machine gate | **done** 2026-10-19: deterministic per processor family | done |
| 3 | **E6b** distance-only baseline on the E2 finds | **done** 2026-10-21 (study-20261020T232528Z-05216058); then Steve's post-hoc tier rule (plan-map-tiers, 2026-10-20) | done |
| 3c | **E3 prospective test**, **registered 2026-10-21** (`2026-10-21-prereg-e3-prospective.md`): finds first validated 2026-10-14 to 2026-12-15, scored on fa1b4198. **Kernels done 2026-10-25**: 6,369 of 6,369 taxa (main 5,679; patch 1 from R_main's pull 681; patch 2 on r7a 9), none left out of H3c. Next: the `--counts-only` check by grade, then the read-out | Steve approved the prereg, date, read-out mode and kernels | read-out about 2026-12-16 |
| 4 | **Presubmission inquiry** to Ecological Monographs | E1 in; ready (`presubmission-inquiry.md`, c375490); Steve reads the core claims, abstract, 3.2, 3.4 and the Discussion first, then sends it himself to the Editorial Office (esajournals@esa.org) | **now / early November 2026** (Steve, 2026-10-29 and 10-30) |
| 5 | **E1c** standard test on real models | **done** (run 2026-10-25; weighted estimate read 2026-11-04) | done |
| 6 | **E1** virtual-species calibration | **done** 2026-10-29: C1 not supported as registered; shift nulls 5–6% false pass, scatter 75–82% | done |
| 7 | **E9** paired hindcast of both labellings | **done** 2026-10-28, compare 2026-10-29: H9 not held; C3 narrowed to coverage (plan-e9, Result) | done |
| 7b | **E2 re-score** | **done** 2026-10-26 (E2 prereg, Results): observed-after set too small for strong maps; within-band and z exploratory | done |
| 8 | **E6a** default-practice Maxent | **done** 2026-10-26, with the paired re-score (Results 3.5, S7) | done |
| 9 | **E12** reproducibility rerun (**running**: a1 and a2 = release 507/507, glmnet leak fixed 5b58f30, arm b on r7a done, 505/507 same grade; block-only step next, Steve's go); E16 descriptives; E17 ODMAP | the frozen release; per-model machine records (feat/result-machine c099bc7, awaiting Steve's review; best merged before the hindcast so every paper job records which processor fitted each model) | December 2026 |
| 10 | Q1 arms (E21, E22) | Vision side, after E2 | November 2026 |
| 11 | P2 items as time allows: E4 full, E6c, E7, E8, E10, E11, E15 | each its own go | December 2026 – January 2027 |
| 11b | **Complete internal draft** with Figures 1–4, Appendix S1 written and every [CHECK] resolved | E1, E1c, E6a, E16, E19/E20 in; E9 as decided | **January 2027** (Steve, 2026-10-25) |
| 12 | **Submission**, with E3's read-out included; E11 nightly stability added at revision | Steve | **late February 2027** (Steve, 2026-10-25) |

E4 feasibility (P1) runs whenever a slot is free; it is read-only work.

---

## Open decisions

Settled 2026-10-13 (Steve): one combined methods and data paper; sole
author, Russell, Stephen D.; training-record ids public for the frozen
release(s) only; compute at the size the claims need; Ecological Monographs
(Method) for now; C5 made a pre-declared question (Q1); C3 narrowed; plan
revised (Path).

1. **Licence:** maps and rasters stay CC BY-SA 4.0 (Steve, 2026-10-13);
   Ecological Monographs sets no data licence. Ecography, GEB and Scientific
   Data stay closed.
2. **Conflict of interest:** "The author declares no conflict of
   interest." (Steve, 2026-10-13.)
3. **Frozen release: settled.** 20261013T191324Z-fa1b4198 (finished
   2026-10-13 19:13 UTC). The hindcast plans from it. Steve item after the
   cutover: the Zenodo re-archive from it (layers, models, training-record
   ids, contributor table), discarding the layers draft held since
   2026-09-29.
3b. **Map tiers (Steve, 2026-10-13):** looser tiers below "strong" so most
   species get some form of map; rules and the evidence thresholds fixed
   before E1 and E2 (E24). Steve chooses which tiers feed which products
   after both results; whether they appear in the paper is separate.
   **Decided 2026-10-20 (Steve), after E6b:** a tier carries downstream
   claims only if it beats the distance-only map, so only strong does;
   moderate and indicative stay drawn as faint weak maps
   (`2026-10-13-plan-map-tiers.md`). Stated in the paper as chosen after
   the result. E1's tier rates are still reported as registered.
4. **Crediting contributors:** the full plan in section 6 adopted (Steve,
   2026-10-13). No individuals named for now (Steve, 2026-10-13); revisit
   before submission. Data item: observer name or username per training record for the
   Zenodo contributor table (asked of the coordinator).
5. **Zenodo:** both records PUBLISHED with Steve's approval: layers
   doi:10.5281/zenodo.23463069 and models doi:10.5281/zenodo.23463939
   (creators Russell, Stephen D., then MycoMap.org; CC BY-SA 4.0). The
   training-record and contributor tables (E19, E20) follow.
6. **Training-record table columns:** settled 2026-10-13 (section 4.1):
   source, source id, taxon, public sequence id, fingerprint, survey-site id
   (blank where the source hides the location). Built as E19 after the frozen
   release. **Columns open again (2026-11-06) until E19 is built. Fingerprint
   column dropped (Steve, 2026-11-07), with no replacement hash: the rows are
   the record set.** The 0.1°
   cells question is settled too. **Licence decided
   2026-10-25 (Steve): CC0 1.0** for the training-record table; the models
   record otherwise stays CC BY-SA 4.0, and the new version states the
   table's licence separately (both licences in the record's rights field,
   with the CC0 file named in the description and README).
7. **Reproducibility across processor families: decided 2026-10-21
   (Steve).** E12 found the spatial block to be the only cross-family
   effect (all 5 differences, 0 of 277 same-block models; shown for the
   507-model sample). Approved: (A) record each taxon's block once and
   reuse it for every learner, retry and refit (method lane builds it; it
   changes no released number; merged on Atlas main c56d2dc); (B) pin
   production fits to r7i until (A) is in a release (operations lane). Not
   adopted: forcing an OpenBLAS kernel. Also approved and merged: a machine
   record per result (BLAS build, threads, processor).
8. **Zenodo models record, provenance: decided 2026-10-21 (Steve).**
   (a) Approved: the metadata-only description edit stating that the
   published counts are after the 76-record exclusion and that most models
   were fitted on the pull before it
   (`docs/paper/zenodo-models-description-edit.md`, method-reviewed);
   the operations lane applies it with Steve's direct OK. (b) The lineage
   table (algorithm, taxon, fitting job, pull sha256) goes into the next
   models deposit version, bundled with the E19 and E20 tables, so the
   record gets one new version, not two.
9. **Title: settled by Steve's pre-stated rule after E1 (2026-10-29).** The
   rule (2026-10-25): if E1 shows false passes under control for Maxent and
   random forests, keep "calibrated" with a continuous score (c); if random
   forests or the 100+ band fail, "null-tested" (a). H1a failed for both
   learners and at 200+ sites, so the title now reads "null-tested trust
   grade" (option a). The z data (weak: Spearman 0.14 with later-find rank)
   would not have carried option (b) either. **Confirmed by Steve,
   2026-10-30.**
10. **C3 after E9: decided 2026-10-28 (Steve), option (a).** C3 stays as a
   short claim with two halves: the null result (wrong names on some
   records do not measurably hurt the maps; E9) and coverage (the taxa only
   DNA can map; E16). The study-compare job on the two E9 releases
   (≤ USD 0.40) was approved and has run (plan-e9, Result, d72cb88).
11. **C1 after E1: decided 2026-10-30 (Steve), the narrower claim.** C1 states
   the registered failure plainly (shifted nulls 5–6% false pass, upper
   bounds above 5%, 10.7% for Maxent at 200+ sites) and then what E1 does
   show: the usual scattered test fails badly, the shifted null cuts false
   passes more than tenfold and selects maps much closer to the truth, at
   low power. No threshold, band or cut-point is changed after the result;
   any further slice is exploratory and labelled.
12. **Public site wording for grades (Steve, 2026-10-30; a site matter, not
   the paper's tests).** The site lane drafts short wording for strong maps
   (a pass that habitat-free patterns also get about 1 time in 20) and for
   maps that are not strong ("not shown", not "wrong"), for Steve's review.
   No grade threshold changes. **Done:** Steve chose two sentences for the
   site Guide's Strong item and one for the Methods grade definitions
   ("A strong map has passed a test that about 1 in 20 maps with no real
   habitat signal also pass, and that misses many real habitat links, so a
   strong grade is good evidence, not proof."); Atlas main 3c77519, live
   with the 2026-11-02 deploy.
13. **Public 0.1° cells of the frozen release: decided 2026-11-04 (Steve).**
   A count-only check found 3 records in the cells file on the Zenodo models
   record that are obscured at iNaturalist today. Fix in the next models
   version only: no request to Zenodo, the old version stays as it is, and the
   frozen release does not change. The next version's cells file and the
   training-record table use the then-current privacy list and each record's
   current obscured status (confirmed 2026-11-05), and Figure 1 is
   drawn from that filtered file, not the current one. Whether the data
   statement says so with the count (Steve, 4.1 and S11). **Settled on
   Zenodo (Steve, 2026-11-05):** next models version only, no request to
   Zenodo, under the rule in item 14. Published 2026-11-14 as
   doi:10.5281/zenodo.24214060 (Steve).
14. **Rule for published archives (Steve, 2026-11-05).** Published archives
   are snapshots: when a source obscures a record after an archive is
   published, the record leaves from the next version on and the published
   version stays as it is, unless the record stands alone in a published
   cell, in which case Steve decides whether to ask the repository to act.
15. **Scope: macrofungi, as in MycoMap Vision (Steve, 2026-11-05).** Title,
   abstract, Introduction and running text say macrofungi where the scope is
   stated; the data do not change and slime moulds stay in, with one line in
   Methods and S2 on what else is there. No slime-mould sentence on the site.
   Title (Steve, 2026-11-05): "MycoMap Atlas: Habitat-suitability maps with a
   null-tested trust grade for DNA-defined North American macrofungi".

---

## Changelog

- **0.23.25 (2026-12-23).** E3 Runs: the read-out's first attempt (2026-12-22) reached its 2-hour deadline and wrote no results; no outcome has been seen. Logged before a second attempt on the same staged pull, image and arguments, with a longer deadline; the first run that writes results is the read-out. Added to Runs in `2026-10-21-prereg-e3-prospective.md`.
- **0.23.24 (2026-12-22).** E3: a dated Implementation note before the read-out pull (Steve's go, 2026-12-21): the read-out pull keeps the registered pull rules (`pull-occurrences --rules=e3-registered`) while Atlas main's pull changed in four ways for the maps; the read-out checks its cached release, reports drop-list removals by entries added after registration separately, and refuses an incomplete name-change log; scoring follows the pull, later than the registered "about 2026-12-16", with the window unchanged. Appended to Deviations in `2026-10-21-prereg-e3-prospective.md`.
- **0.23.23 (2026-11-24).** E1e: dated addendum to the seed-2 resume note before the resumed launch (Steve): the 11/25 nightly skipped once, so the attempt runs its full 20 h cap, untrimmed; registry entry `2026-11-24-large-taxon-rule-seed2-resume-addendum.md`; E1e evidence-plan row updated.
- **0.23.22 (2026-11-24).** Presubmission inquiry, two wording corrections (Steve): code on GitHub, with a revised models version and the training-record identifiers to be deposited (the code is archived on Zenodo upon acceptance); the gain at finds more than 100 km away marked descriptive. Header records the 2026-11-24 changes; summary rewrapped, no word changed by it; 289 words.
- **0.23.21 (2026-11-24).** Presubmission inquiry, four fixes (Steve): the promised comparison with structure-keeping nulls dropped (never run); "6,369 taxa, nearly all macrofungi"; the 5–6% described as close to the pre-registered 5% but not within its bound; the related-work line names no journal. Summary 279 words.
- **0.23.20 (2026-11-24).** E3: a dated clarification that the read-out reads release fa1b4198 as built, with a check of cached maps owed before the read-out (Steve), appended to Deviations in `2026-10-21-prereg-e3-prospective.md` (commit 11f31008d).
- **0.23.19 (2026-11-23).** E1e: seed 2 stopped at its 5 h deadline with 1,378 of 1,400 species saved, unread. Resume note added before the one resumed attempt (Steve), registry entry `2026-11-23-large-taxon-rule-seed2-resume-note.md`; E1e evidence-plan row updated. Added under `docs/experiments/calibration/`, where the entries cite them: the seed-2 readers (registered, v2 for the addendum, v3 for the resume note, and the v3-vs-v2 diff), the outcome-blind log digest, the first attempt's file hashes (names and hashes only), the grid script and its output, and E1d's two readers and their outputs. Four of these were handed off with CRLF line endings and are stored LF, so their git hashes differ from the cited ones: read_seed2.py CRLF 2d588cf3… / LF f66233a4…; run-20261121-grid.txt e3175fbf… / 78f9b48e…; run-20261121-read.txt 6f2422d6… / 75416c9c…; run-20261120-partial-read.txt 910b4614… / c11eadae….
- **0.23.18 (2026-11-23).** E1e addendum added before seed 2 ran (Steve): a false-pass interval wholly below 5% counts as conservative, not a failure; registry entry `2026-11-23-large-taxon-rule-seed2-addendum.md`; E1e evidence-plan row notes the amendment.
- **0.23.17 (2026-11-22).** E1e in the evidence plan; erratum on the E1d row (3 learner-species of seed 1 unscored, not 2; tables stand); Appendix S1 Section S10.1c PENDING points to the seed-2 check (Steve).
- **0.23.16 (2026-11-22).** Pre-registration added, before seed 2 ran: the stricter null test at 200 or more sites and its check on fresh virtual species (E1e; Steve), registry entry `2026-11-22-large-taxon-rule-seed2.md` (commit 392e26b4e). No paper text changes until seed 2 is read.
- **0.23.15 (2026-11-22).** Editorial (coordinator): in 3.8, the sentence on map agreement moved ahead of the E1d text so it stays with E11's two nightly releases.
- **0.23.14 (2026-11-22).** The pooled near-line null test measured on E1's virtual species (E1d, declared deviation; held, Steve): 3.8, evidence plan; Appendix S1 Sections S5.3 and S10.1c; cost ledger; registry entry `2026-11-21-null-rule-calibration.md`.
- **0.23.13 (2026-11-20).** Strong share by detection sites and occupied 100 km blocks (descriptive; Steve): one sentence in 3.3; Appendix S1 Section S4.5 and Figure S1 (`figures/figS1.py`, `figS1.svg`, `figS1-data.md`); registry entry `2026-11-20-pass-by-sites-and-spread.md`.
- **0.23.12 (2026-11-19).** Grade stability between nightly releases (E11, descriptive; Steve): 2.3, 3.3, 3.8, 4.3, Limits, evidence plan; Appendix S1 Section S10.1c; registry entry `2026-11-19-e11-grade-stability.md`.
- **0.23.11 (2026-11-14).** The 14 November 2026 models version in the text (Steve): 2.6, 4.1, 4.2, Open Research; Appendix S1 Sections S10 and S11; registry entry `2026-11-08-cells-now.md`; 4.1's iNaturalist accuracy rule stated exactly (over 1,000 m), and the same phrase in `2026-11-07-fingerprint-sizing.md`.
- **0.23.10 (2026-11-14).** The 14 November 2026 models version (doi:10.5281/zenodo.24214060) cited: front matter, Appendix S1 Section S11 table, open decision 13.
- **0.23.9 (2026-11-07).** Privacy statements scoped to what is true (Steve): 2.6, 4.1, 4.3 and Open Research; Appendix S1 Sections S10 and S11, with the live-site correction in S10.1 and two registry entries (`2026-11-07-live-cells-counts.md`, `2026-11-07-fingerprint-sizing.md`).
- **0.23.8 (2026-11-07).** 4.1: which iNaturalist records the pull leaves out, stated as the code does it (cached answer at the pull; 36 kept with no answer; 3 obscured later remain).
- **0.23.7 (2026-11-07).** Open decision 6 and E19's row: the fingerprint column is dropped (Steve), with no replacement hash.
- **0.23.6 (2026-11-06).** Open decision 6: E19's columns open again until it is built.
- **0.23.5 (2026-11-05).** Open decision 13 settled on Zenodo (Steve): next models version only.
- **0.23.4 (2026-11-05).** Tables 1 and 2 drafted (`tables.md`); 3.3's failed models corrected from 1,801 to 1,797, the count by grade (1,801 is the registry's tier count; the old four grades summed to 9,045, not 9,041).
- **0.23.3 (2026-11-05).** What else is in the data, measured by Vision's lists (`2026-11-05-frozen-macrofungi-scope.md`): 2.1 and S2; slime-mould count corrected to 44 names and 64 records.
- **0.23.2 (2026-11-05).** Title chosen (Steve): "…for DNA-defined North American macrofungi", 112 characters; the abstract keeps the scale (9,041 models of 6,369 taxa).
- **0.23.1 (2026-11-05).** Frozen release's contents from the registry (`2026-11-04-frozen-kingdoms.md`): slime moulds in 2.1 and S2; one plant record in Limits and S2.
- **0.23.0 (2026-11-05).** Scope is macrofungi, as in MycoMap Vision (Steve); "fungi and slime moulds" taken out; Methods 2.1 and S2 say what else is in the data (counts pending). Title and inquiry follow once Steve picks the title.
- **0.22.6 (2026-11-05).** Scope wording cut back to what is measured (none of the flagged names is strong; the check is not proof); abstract, Introduction and 2.1 marked pending Steve's review.
- **0.22.5 (2026-11-05).** Open decision 13 back open on Zenodo; item 14, Steve's rule for published archives.
- **0.22.4 (2026-11-05).** Scope: fungi and slime moulds (Steve); abstract, Introduction and 2.1 say so, with the frozen release's 3 slime-mould models. Data statement's ending matches the confirmed filter.
- **0.22.3 (2026-11-05).** Data statement on later obscuring, with the count (Steve; 4.1, S11).
- **0.22.2 (2026-11-04).** Open decision 13 closed (Steve): fix in the next models version only; Figure 1 from the filtered cells.
- **0.22.1 (2026-11-04).** E1c independently recomputed by the method lane
  (matches); Mushroom Observer placement numbers from the registry
  (`2026-11-04-mo-place-classes.md`) in Limits and S2.4b; figure tables moved
  to Markdown.
- **0.22.0 (2026-11-04).** E1c read: 84.2% [82.2, 85.9] of models passing
  the standard test are not strong (C1, abstract, 3.3, Discussion, S5).
- **0.21.4 (2026-11-04).** Evidence-plan and Path rows caught up (E1c run done, read-out outstanding; E6a, E9, E2 re-score done); OD13: possibly obscured records in the public cells.
- **0.21.3 (2026-10-30).** E16 Part 2 into 3.1, the Introduction, 4.1,
  Limitations and S2 (sources, sites, states, validation lag, naming
  recount, drop-list reach, privacy); MyCoPortal reported as one portal.
- **0.21.2 (2026-10-30).** Steve: C1 narrower (OD11), title 'null-tested' confirmed (OD9), inquiry to go now (Path 4), site grade wording to be drafted (OD12). Open decisions 7 and 10, dropped by mistake in 1676fb5 and a5abb9d, restored.
- **0.21.1 (2026-10-29).** E9 compare (d72cb88): 1.8% of records relabelled; maps agree (Spearman 0.958) but strong grades move (44 of 77/99 strong under both); C3 and 3.6.
- **0.21.0 (2026-10-29).** E1 read out (prereg Result, bcf981c): C1 not
  supported as registered (shift false pass 5.8% and 4.9%, upper bounds
  above 5%; 10.7% for Maxent at 200+); scatter 75–82%; power 13–21% for
  strong-signal species, 0 for weak; passing selects better maps. C1,
  abstract, Introduction, 3.2, Discussion, Limitations rewritten; title
  "null-tested" by Steve's pre-stated rule (Open decision 9).
- **0.20.2 (2026-10-28).** E16 Part 1: provisional names 50.1% of modelled taxa, 45.3% of strong (C3, abstract, 3.6, Discussion).
- **0.20.1 (2026-10-28).** Open decision 10 closed: C3 kept as a short claim (null result + coverage).
- **0.20.0 (2026-10-28).** E9 read out (plan-e9 784700c): H9 not held, no
  detectable difference between DNA and record-name maps on later finds;
  C3 narrowed to coverage per the registered rule (claim, abstract,
  Introduction, 3.6, Discussion).
- **0.19.4 (2026-10-26).** 3.5 rewritten on E6a's paired, same-footing numbers (plan-e6a 8de9210).
- **0.19.3 (2026-10-26).** E2 re-scores: observed-after set too small for
  strong maps (untested); within-band ordering holds at 5–49 sites
  (exploratory); z weakly related to later finds (Open decision 9); backlog
  limitation.
- **0.19.2 (2026-10-26).** Results 3.5: E6a (default practice passes its own test for 99%; higher top-half share, lower beats-effort than strong maps; cautions; paired comparison requested).
- **0.19.1 (2026-10-25).** C3 off hold: E9 redesigned as a paired hindcast (Steve); E2 re-score approved; Path 7, 7b, 3.6.
- **0.19.0 (2026-10-25).** After the independent review (Steve's
  decisions): timeline re-planned (inquiry mid-December, internal draft
  January, submission late February with E3); C2 "modestly", mean rank and
  new places stated, 100–500 km labelled descriptive; C3 on hold with E9;
  C4 nightly stated as planned, 3–19-site taxa apart; "every fungus" and
  "calibrated" softened; Discussion recommendations numbered.
- **0.18.6 (2026-10-25).** Training-record table licence CC0 (Steve); stated separately in the next models version.
- **0.18.5 (2026-10-25).** E3 kernels complete (6,369/6,369); Path 3c.
- **0.18.4 (2026-10-21).** Zenodo models description edit live; block reuse and machine record merged (Atlas main c56d2dc); S2.4 detail on the 71 taxa.
- **0.18.3 (2026-10-21).** Open decision 8 decided (Steve): Zenodo description edit approved (ops applies); lineage table in the next models version with E19/E20.
- **0.18.2 (2026-10-21).** Provenance: the published pull is after the 76-record exclusion, most models were fitted on the pull before it (front matter, 4.1, E19); Zenodo models description edit drafted for Steve.
- **0.18.1 (2026-10-21).** Open decision 7 decided (Steve): block recorded once and reused; r7i pinned until then; no OpenBLAS kernel forcing; per-result machine record.
- **0.18.0 (2026-10-21).** E12 complete (plan-e12 095a899): every
  cross-family difference comes with a changed spatial block, 0 of 277
  same-block models differ; Open decision 7 carries the method lane's
  recommendation, pending Steve.
- **0.17.9 (2026-10-21).** E12 weighted rates (plan-e12 3f86472): grade
  changes across families 0.43% [0.00, 1.24], κ 0.9895; ESM 0%, full models
  4.67%; in 2.6, Limitations, C4 and S10.
- **0.17.8 (2026-10-21).** 4.3: API, rate limits and problem reporting (ops).
- **0.17.7 (2026-10-21).** E3 registered (Steve): one read-out of finds
  validated 2026-10-14 to 2026-12-15 on fa1b4198; Path 3c, 3.4.
- **0.17.6 (2026-10-21).** E3 is not accumulating (nightly and daily unit off); Path row 3c, start pending Steve.
- **0.17.5 (2026-10-21).** 4.2 cites both DOIs; 4.3 usage notes drafted;
  claim status tags for Q1 and C4 updated.
- **0.17.4 (2026-10-21).** Introduction trimmed to ~800 words; abstract Q1
  sentence; nightly and the training-record deposit stated as they are;
  stale section notes updated.
- **0.17.3 (2026-10-21).** Presubmission inquiry on hold until E1 (Steve);
  "designed to rebuild nightly" while the nightly is off; training-record
  ids "will be deposited".
- **0.17.2 (2026-10-21).** E12 arm b: 502/507 identical and 505/507 same
  grade across processor families (2.6, S10, Limitations); attribution to
  the block pending the block-only step.
- **0.17.1 (2026-10-21).** grade_tiers written up (3.3, C4, abstract,
  Discussion): 9,041 models of 6,369 taxa, 576 strong of 470 taxa; none
  strong at 100+ sites. The earlier 9,042 was R_main's fitted count
  (costs.md), before the release's later steps.
- **0.17.0 (2026-10-21).** E2 and E6b written up: Results 3.4, C2,
  abstract, Methods 2.3 (tiers, the post-hoc distance bar) and 2.5 (kernel).
- **0.16.6 (2026-10-19).** 69 predictor bands confirmed from the deposit.
- **0.16.5 (2026-10-19).** Models record published
  (doi:10.5281/zenodo.23463939); both data records cited.
- **0.16.4 (2026-10-18).** First DOI: Zenodo layers published; hindcast
  finished (8,606 fitted, 289 CPU-h, ~$5.71).
- **0.16.3 (2026-10-18).** Limitations: at most 4 of 124,955 hindcast
  training records were post-cutoff; test-find exclusion list sent to the
  experiments lane.
- **0.16.2 (2026-10-18).** E2 deviation: exact check, two records trained
  hindcast models.
- **0.16.1 (2026-10-18).** E2 deviation logged before scoring (≤ 4
  post-cutoff records in training, excluded from scoring); obscured-check
  number collision (21 records lost) in Limitations.
- **0.16 (2026-10-18).** Q1 answered (Vision place-signal arms on the
  hindcast): weakly yes; loses to the DNA kernel by 0.2 points; projection
  not valid beyond 500 km. Hindcast release recorded.
- **0.15.8 (2026-10-18).** ESM range corrected to 3–49 sites (ESM alone at
  3–19); privacy wording mirrors the Zenodo records (hides, obscures or may
  hide).
- **0.15.7 (2026-10-18).** Tracker backfill under the old grading logged
  as background for E3 (new sites 82% top half; old pass vs not barely
  separate).
- **0.15.6 (2026-10-18).** Twins after the Mushroom Observer backfill: 20
  far pairs in the next pull (the frozen pull keeps 146).
- **0.15.5 (2026-10-18).** Twins: the 146 far pairs touch 132 taxa (39
  small-site), mostly unchecked Mushroom Observer points (880 of 8,003
  eligible MO records).
- **0.15.4 (2026-10-18).** Cross-posted twins quantified (~1,630 pairs;
  146 over 5 km apart may double a detection site).
- **0.15.3 (2026-10-18).** Resumed: v1 cutoff holds, the hindcast proceeds
  as pre-registered (dry run 124,955 of 133,235 records kept, 0 undated);
  cross-posted twin records added to Limitations.
- **0.15.2 (2026-10-18).** Paper runs paused by Steve pending Vision v2
  curation.
- **0.15.1 (2026-10-13).** Cutover done (23:03 UTC); E3 start date pending.
- **0.15 (2026-10-13).** Frozen release pinned: 20261013T191324Z-fa1b4198,
  with its full lineage.
- **0.14 (2026-10-13).** Abstract skeleton (under 350 words) with
  placeholders.
- **0.13 (2026-10-13).** Discussion drafted as prose (~900 words) with
  placeholders for results.
- **0.12 (2026-10-13).** Methods cut to the lean budget (~1,700 words);
  the previous text moved unchanged into Appendix S1 Sections S2 (S2.0),
  S3, S4, S9 and S10.
- **0.11 (2026-10-13).** Looser map tiers pre-specified (E24): moderate
  (shift p ≤ 0.20), indicative (AUC > 0.5, Boyce > 0), with a continuous
  variant; added to the E1 and E2 pre-registrations as secondary analyses.
- **0.10.1 (2026-10-13).** Reproducibility: scores of the other 573
  refreshed models identical; same-machine refits bit-identical.
- **0.10 (2026-10-13).** Second cleaning recorded (54 non-fungal records;
  76 removed in all; 129-id list); data-error and limitation passages cut
  to a few sentences with the detail in Appendix S1: Section S2.
- **0.9.10 (2026-10-13).** Frozen release = the refresh's finished release
  (id pending); E12 first step placed right after the hindcast, with its
  stop rule.
- **0.9.9 (2026-10-13).** Reproducibility: of the three changed Maxent
  fits, one is a near-tie and two had every candidate's score move across
  machines (mechanism unknown); E12 becomes a planned grade-stability test.
- **0.9.8 (2026-10-13).** Reproducibility claim corrected: 573 of 576
  strong models refit within float32 tolerance; 3 tuned Maxent models chose
  different settings (originals kept); "across machines" until the
  processor per model is known; E12 extended.
- **0.9.7 (2026-10-13).** Naming limitation: a third kind (sequences
  flagged as another observation's), ≈ 527 named / ≈ 2,287 left out.
- **0.9.6 (2026-10-13).** Naming limitation widened to contaminant-flagged
  sequences as well as set-aside ones (≈ 502 records named by them, ≈ 2,281
  left out).
- **0.9.5 (2026-10-13).** Provisional strong-map count (576 models, 470
  taxa, ~7%) in C4 and the Discussion; the like-for-like old-test
  comparison is E1c.
- **0.9.4 (2026-10-13).** Limitation: set-aside ("trash") sequences used
  for naming in the frozen pull (≈ 380 records named by them, 2,023 left
  out), fixed from the next pull.
- **0.9.3 (2026-10-13).** Provisional rebuild facts and release lineage
  (3.3, costs.md).
- **0.9.2 (2026-10-13).** Steve: no refit for background exposure; shares
  stated openly (18 taxa above 1%, 71 above 0.5%, all small-site).
- **0.9.1 (2026-10-13).** Limitation quantified: 19 of 8,803 survey sites;
  median 0.13% (max 0.45%) of a model's background sites.
- **0.9 (2026-10-13).** Lean main text, detail to the appendix (Steve):
  a word budget (~5,500), four figures and two tables in the main text, and
  Appendix S1 reorganised into sections S1–S11.
- **0.8.3 (2026-10-13).** Limitations paragraph and exclusion-list note on
  the targeted fix, from the rebuild lane.
- **0.8.2 (2026-10-13).** How the mislabelled rows were found: Vision's
  photo audit (to confirm with Steve).
- **0.8.1 (2026-10-13).** Data-error paragraph with the exact taxa and the
  skunk record.
- **0.8 (2026-10-13).** Data errors found and removed (75 mislabelled
  iNaturalist ids; 22 in the pull): the frozen release is the refresh of a
  cleaned release, and the hindcast reads the cleaned pull.
- **0.7.9 (2026-10-13).** E1 species per cell doubled (counts only) after
  the calibration pilot priced the study at about a fifth of the estimate.
- **0.7.8 (2026-10-13).** Hindcast code pushed early (feat/hindcast
  ba03e73), checked against the E2 pre-registration; E9 runs through the
  same private-job code.
- **0.7.7 (2026-10-13).** Cost and time ledger (E23, `costs.md`), section
  4.4 and Table 5 (Steve).
- **0.7.6 (2026-10-13).** Training-record table columns settled (E19).
- **0.7.5 (2026-10-13).** Predictors corrected to the production layer
  manifest: 69 bands, 29 host genera + conifer share (the public Methods
  page says 75 and 16 further genera); background cap 10,000 non-detection
  sites; no external name authority (ODMAP).
- **0.7.4 (2026-10-13).** Verified reference list (`references.md`, 44
  entries, two datasets without DOI); Introduction cites the fungal SDM review
  and the Red List gap.
- **0.7.3 (2026-10-13).** Tolerances corrected to float32 storage
  precision; record-level privacy rule applied to the 0.1° cells (about 0.5%
  of records dropped, no refit); training-record columns to confirm.
- **0.7.2 (2026-10-13).** Contributor table confirmed by Steve: names by
  source as public there, counts only, opt-out.
- **0.7.1 (2026-10-13).** ODMAP protocol drafted (Appendix S1, Section S1).
- **0.7 (2026-10-13).** Introduction drafted as prose (~1,000 words);
  contributor table shape and opt-out in 4.1.
- **0.6.6 (2026-10-13).** Contributor credit plan adopted; licence stays
  CC BY-SA (Steve).
- **0.6.5 (2026-10-13).** Validation paragraph filled from the data
  inputs lane: the automatic-validation rule and approximate manual/automatic
  shares; E7b gains the "automatic-only excluded" arm.
- **0.6.4 (2026-10-13).** Design questions from the experiments lane
  settled before code: E1 amended (realised-count bands, weak-signal
  matching, bell-only breadth, absolute realised breadth, RF nulls kept);
  E1c details; E6b pre-registered (paired with each model on its AOA
  cells); E9 and E6a planned (E6a on the hindcast pull, maxnet
  default.features, uniform nulls).
- **0.6.3 (2026-10-13).** Conflict of interest: none (Steve). Contributor
  credit proposal. Zenodo layers: discard and re-archive at the frozen
  release.
- **0.6.2 (2026-10-13).** Source-privacy rule (Steve): hidden, obscured
  and unknown-privacy records keep that status in every published dataset
  and get no survey-site membership; site membership otherwise un-held;
  pending check on the 0.1° cells. Budget confirmed; experiments session.
- **0.6.1 (2026-10-13).** Reproducibility claim in 2.11 from the rebuild
  lane (byte-identical within a processor family; stated tolerances across
  families); E12 design split accordingly.
- **0.6 (2026-10-13).** Plan revised (Steve via the coordinator): C5 became
  pre-declared question Q1; C3 narrowed to what E9 and E16 support; C4 states
  the strong share and what weak and failed maps are for; E1 gains a
  signal-strength axis; new E1c (standard test on real models); E6b runs
  first after E2; validation paragraph in 2.1; the frozen release is 5 km;
  training-record ids public for frozen releases only; a Path section with
  gates and a January 2027 submission aim.
- **0.5.1 (2026-10-13).** Frozen release = the full-view refresh's
  finished release; E1 and E2 pre-registered; reproducibility claim marked
  [CHECK]; survey-site membership column held.
- **0.5 (2026-10-13).** Shaped to Ecological Monographs (Method): submission
  format section, Open Research statement draft, AI disclosure in three
  places, conflict-of-interest slot, one Appendix S1 with sections,
  presubmission inquiry draft.
- **0.4 (2026-10-13).** Appendix B rewritten: scope two ways, top five
  for a combined paper with review times and comparable papers; Ecological
  Monographs recommended. C1 reworded and Introduction extended for prior
  work on structure-keeping nulls (Osborne et al. 2022; Ridder et al. 2024).
- **0.3.1 (2026-10-13).** Pre-declaration cited as b78609d (plan approved
  5c9a4b6, unchanged); v1-test confirmation and its leakage rule; "Atlas
  E<n>" citation note.
- **0.3 (2026-10-13).** C5 added: Atlas maps as Vision's place signal
  (pre-declared arms moved here from the Vision paper, Steve), with methods
  2.12, results 3.9, Figure 9, E21–E22.
- **0.2 (2026-10-13).** Steve's decisions: combined methods and data paper
  (new section 4, the data resource), sole author, public training-record
  ids, budget at the size the claims need (E1, E6a, E9 resized). E2 approved
  as the full graded hindcast. Hindcast fairness noted in Discussion.
- **0.1.1 (2026-10-13).** Appendix B venue facts and recommendation; E1b
  results in 3.2; null-model debate references in the Introduction.
- **0.1 (2026-10-13).** Skeleton: core claims, outline, figure and table
  plan, methods drafted from the Methods page, evidence plan, open decisions.
