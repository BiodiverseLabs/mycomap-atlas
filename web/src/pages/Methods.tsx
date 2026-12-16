import type { ReactNode } from "react";
import { useQuery } from "@tanstack/react-query";
import { Link } from "wouter";
import { ArrowUpRight } from "lucide-react";

import { GithubMark } from "@/components/Common";
import RecordFlow from "@/components/RecordFlow";
import { PageHeader } from "@/components/Layout";
import { GITHUB_URL, SOURCES } from "@/lib/contract";
import { usePageMeta } from "@/lib/usePageMeta";
import { formatNumber } from "@/lib/utils";
import { getStatus, getTracker } from "@/lib/api";
import {
  SUBSETS_DISTANCE,
  SUBSETS_MAIN,
  PAUSED_NOTE,
  TRACKER_CAVEAT,
  gradeLabel,
  longDate,
  percent,
  schemeLabel,
  schemeRows,
  scoringPaused,
  subsetLabel,
  type Tracker,
  type TrackerRow,
} from "@/lib/tracker";

// The method in full, for someone deciding whether to build on Atlas. Numbers
// here come from the README's measurements; when a setting changes in R/,
// change it here in the same pull request.

const SECTIONS: { id: string; title: string }[] = [
  { id: "brief", title: "In brief" },
  { id: "records", title: "Records" },
  { id: "grid", title: "The grid" },
  { id: "predictors", title: "Environmental predictors" },
  { id: "background", title: "Sites and effort" },
  { id: "selection", title: "Choosing predictors" },
  { id: "models", title: "The models" },
  { id: "evaluation", title: "Evaluation" },
  { id: "stood-up", title: "How the maps stood up" },
  { id: "thresholds", title: "How much data a map needs" },
  { id: "maps", title: "Drawing the maps" },
  { id: "reproducibility", title: "Reproducibility" },
  { id: "limits", title: "What the maps are not" },
  { id: "next", title: "What comes next" },
  { id: "cite", title: "Cite and contribute" },
];

function Section({ id, title, children }: { id: string; title: string; children: ReactNode }) {
  return (
    <section id={id} className="scroll-mt-24">
      <h2 className="font-display text-2xl text-[#4a3728] mb-3">{title}</h2>
      <div className="space-y-3">{children}</div>
    </section>
  );
}

function Table({ head, rows }: { head: string[]; rows: ReactNode[][] }) {
  return (
    <div className="overflow-x-auto rounded-lg border border-[#A87146]/15">
      <table className="w-full text-sm">
        <thead className="bg-[#f8f5f0] text-xs uppercase tracking-wider text-muted-foreground">
          <tr>
            {head.map((h) => (
              <th key={h} className="px-3 py-2 text-left font-medium">
                {h}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((row, i) => (
            <tr key={i} className="border-t border-[#A87146]/10 align-top">
              {row.map((cell, j) => (
                <td key={j} className="px-3 py-2">
                  {cell}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

/** One scheme's table of finds: by grade, and by new site or distance. */
function StoodUpTable({ tracker, scheme, subsets }: { tracker: Tracker; scheme: string; subsets: readonly string[] }) {
  const rows = schemeRows(tracker, scheme, subsets);
  if (!rows.length) return null;
  const cell = (r: TrackerRow) => [
    gradeLabel(scheme, r.grade),
    subsetLabel(r.subset),
    r.places.toLocaleString("en-US"),
    r.ranked.toLocaleString("en-US"),
    percent(r.top_half),
    percent(r.top_tenth),
    percent(r.beats_effort),
    percent(r.beyond_reach),
    r.aoa === "unknown" ? "not kept" : percent(r.outside_aoa),
  ];
  return (
    <Table
      head={["Maps", "Finds", "Places", "Ranked", "Top half (50%)", "Top tenth (10%)", "Beat effort (50%)", "Beyond reach", "Outside applicability"]}
      rows={rows.map(cell)}
    />
  );
}

function StoodUp() {
  const tracker = useQuery({ queryKey: ["tracker"], queryFn: getTracker });
  const t = tracker.data;
  if (!t || t.status !== "tracking") {
    return <p>The first scores appear here once records validated after the rebuild have been counted.</p>;
  }
  const schemes = ["shift", "skill"].filter((s) => t.rows.some((r) => r.scheme === s));
  const finds = t.finds;
  return (
    <>
      <p>
        Counted since {longDate(t.since)}
        {t.latest_find_on ? `, to finds validated on ${longDate(t.latest_find_on)}` : ""}:{" "}
        {(finds?.by_status.scored ?? 0).toLocaleString("en-US")} finds scored on a map; besides them,{" "}
        {(finds?.by_status.no_map ?? 0).toLocaleString("en-US")} finds of species with no map yet and{" "}
        {(finds?.by_status.not_in_release ?? 0).toLocaleString("en-US")} under a name the map&rsquo;s release did not know.{" "}
        {finds?.retracted ? `${finds.retracted.toLocaleString("en-US")} later lost their validation or were renamed, and are left out.` : ""}
      </p>
      {scoringPaused(t) && <p className="font-semibold text-[#4a3728]">{PAUSED_NOTE}</p>}
      {schemes.map((scheme) => (
        <div key={scheme} className="space-y-3">
          <h3 className="font-semibold text-[#4a3728]">{schemeLabel(scheme)}</h3>
          <StoodUpTable tracker={t} scheme={scheme} subsets={SUBSETS_MAIN} />
          <StoodUpTable tracker={t} scheme={scheme} subsets={SUBSETS_DISTANCE} />
        </div>
      ))}
      <p className="text-sm">
        A dash means too few places to give a share ({t.min_ranked_for_share ?? 30} ranked places are needed).
        The full table, with intervals, Boyce indices and each release on its own, is at{" "}
        <a href="/api/tracker" className="underline">/api/tracker</a>.
      </p>
    </>
  );
}

function Ext({ href, children }: { href: string; children: ReactNode }) {
  return (
    <a href={href} target="_blank" rel="noreferrer" className="text-myco-green hover:underline">
      {children}
    </a>
  );
}

const dataset = (id: string) => SOURCES.datasets.find((d) => d.id === id)!;

function DatasetLink({ id }: { id: string }) {
  const d = dataset(id);
  return <Ext href={d.url}>{d.name}</Ext>;
}

const Sci = ({ children }: { children: ReactNode }) => <span className="sci">{children}</span>;
const B = ({ children }: { children: ReactNode }) => <strong className="text-[#4a3728]">{children}</strong>;

// The records behind the release this site serves, from /api/status, so the
// count stays current as releases change.
function ReleaseRecords() {
  const status = useQuery({ queryKey: ["status"], queryFn: getStatus });
  const release = status.data?.release;
  if (!release?.records || !release.taxa) return null;
  const pulled = release.dataPulledAt ? longDate(release.dataPulledAt.slice(0, 10)) : null;
  return (
    <>
      The release this site serves was built from{" "}
      <B>
        {formatNumber(release.records)} records across {formatNumber(release.taxa)} taxa
      </B>
      {pulled ? `, pulled on ${pulled}` : ""}.{" "}
    </>
  );
}

// Where mycomap.org's records went before the pull, from /api/status: absent
// (so nothing is drawn) until a full pull has counted them and they add up.
function PullFlow() {
  const status = useQuery({ queryKey: ["status"], queryFn: getStatus });
  const flow = status.data?.waterfall;
  return flow ? <RecordFlow data={flow} /> : null;
}

export default function Methods() {
  usePageMeta({
    title: "Methods",
    description:
      "How every Atlas habitat map is made: the records, the background, the environmental layers, the models and their spatially blocked evaluation.",
  });
  return (
    <>
      <PageHeader title="Methods">
        How every Atlas map is made, in enough detail to judge it, reproduce it or build on it. The
        code for each step is linked; the datasets and packages are listed with their sources on{" "}
        <Link href="/sources" className="text-myco-green hover:underline">
          Data and sources
        </Link>
        .
      </PageHeader>
      <div className="container mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div className="grid gap-10 lg:grid-cols-[13rem_1fr]">
          <nav className="hidden lg:block" aria-label="On this page">
            <ol className="sticky top-24 space-y-1 text-sm">
              {SECTIONS.map((s) => (
                <li key={s.id}>
                  <a href={`#${s.id}`} className="block text-[#5c4a3a] hover:text-myco-green">
                    {s.title}
                  </a>
                </li>
              ))}
            </ol>
          </nav>

          <div className="min-w-0 max-w-3xl space-y-10 text-[#5c4a3a] leading-relaxed">
            <Section id="brief" title="In brief">
              <p>
                A habitat map answers one question: given the climate, soil and cover of a place,
                how much does it resemble the places this fungus has been found? Atlas answers it
                for every North American fungus with enough DNA-confirmed collections, with up to
                three models or, where sites are few, an ensemble of small ones, and publishes the
                maps, the scores, the code and the intermediate data so that the answer can be
                checked and reused.
              </p>
              <ol className="list-decimal space-y-1 pl-5">
                <li>Pull every MycoMap collection whose name was confirmed by DNA.</li>
                <li>Describe every cell of North America (5 km) with 69 environmental predictors, including which trees grow there and what kind of forest it is.</li>
                <li>Gather all collections into survey sites, and for each species mark the sites where it was found and the sites where people collected other fungi but not it.</li>
                <li>Fit Maxent, boosted trees and a random forest to the same sites, with collecting effort as a predictor for the trees, held fixed when the map is drawn, so the model learns habitat, not where people collect.</li>
                <li>Tune each model and score it on whole regions it never saw, blocks as wide as the species' finds are spatially alike.</li>
                <li>Test each map against null models, random handfuls of collections fitted the same way; a map that cannot beat them is drawn faint and kept out of Explore.</li>
                <li>Draw each map only where conditions resemble the sites it learned from, as strongly as it beat its nulls, and average the passing models into one map beside a layer of where they disagree.</li>
                <li>Publish maps and scores as a versioned, reproducible release.</li>
              </ol>
            </Section>

            <Section id="records" title="Records">
              <p>
                A record trains a model only when its name is confirmed by DNA: it is{" "}
                <B>green in at least one MycoMap validation project</B>, whatever another project said. Photo
                identifications, herbarium names and unassessed records are left out. An old
                species concept can be wrong even after its synonyms are sorted out, and a model
                trained on a wrong name draws a confident, wrong map.
              </p>
              <PullFlow />
              <p>A record must also:</p>
              <ul className="list-disc space-y-1 pl-5">
                <li>have coordinates that are present and not obscured;</li>
                <li>be accurate to within 1 km, where an accuracy was recorded;</li>
                <li>
                  from Mushroom Observer, carry a GPS point the observer shows, or a named location
                  small enough that its centre is within 5 km of all of it. The coordinate is taken
                  from Mushroom Observer's own answer, that GPS point or else that centre, because
                  mycomap.org's copy often holds the centre of a larger place;
                </li>
                <li>
                  from MyCoPortal, carry MyCoPortal's own coordinates accurate to 5 km, or a place
                  that is not a county's or state's centre shared by records from other places;
                </li>
                <li>lie in North America (United States, Canada, Mexico, Puerto Rico, US Virgin Islands);</li>
                <li>
                  carry a species-level name from its DNA. Provisional names count. The name is the
                  one on the record&rsquo;s approved sequences, not the record&rsquo;s own, which is
                  often never updated after the sequence is named. A record whose sequences name two
                  species, or only a genus, or that has no approved named sequence, is left out.
                </li>
              </ul>
              <p>
                <ReleaseRecords />
                A record that one project marks green and another red still counts (since 30
                September 2026): the green project settled the name. Each taxon page says which
                years its records come from, and how many were collected before the climate period
                the maps use.
              </p>
              <p>
                On 13 October 2026, 76 records were left out before fitting as errors in their
                source data, most of them with sequence names that are not fungi.
              </p>
              <p>
                Provisional names such as <Sci>Mycena</Sci> sp. &lsquo;IN10&rsquo; are DNA clusters
                with no formal name yet. They are about half of the taxa with at least 3 localities,
                and a third of those with 20 or more. They are codes, not ranges, and can be renamed
                or re-clustered, so{" "}
                <B>a model belongs to its record set, not to its name</B>. Each taxon's records are
                hashed into a fingerprint, and a model is refitted when the fingerprint changes.
              </p>
              <p>
                Names are joined before fitting. Spellings of one name (quote marks, spaces, an
                author citation) are one taxon. So is an earlier name that MycoMap now files under
                one current name: its records are modelled under the current name. A name MycoMap
                splits between two species stays as it is.
              </p>
              <p>
                Exact coordinates never leave the machines that fit the models. Anything drawn on
                this site is aggregated to 0.1° cells, and anything published is 1 km or coarser.
                That floor is the same for every taxon: none is hidden or drawn coarser. A record
                whose source hides, obscures or may hide its place is left out of the published
                collection cells.
              </p>
            </Section>

            <Section id="grid" title="The grid">
              <p>
                Everything is modelled on a <B>North America Albers Equal Area Conic</B> projection,
                so a cell covers the same ground in Oaxaca and in Nunavut. That matters twice:
                habitat area is reported in km², and spatial blocking needs real distances. Two
                grids share one extent and their cells nest exactly.
              </p>
              <Table
                head={["Grid", "Cell", "Cells", "Used for"]}
                rows={[
                  ["draft", "5 km", "3.7 million", "every map and release on this site"],
                  ["production", "1 km", "94 million", "defined, not yet used"],
                ]}
              />
            </Section>

            <Section id="predictors" title="Environmental predictors">
              <p>
                Sixty-nine predictors, two of which only say which source described a cell. All
                but the host trees and forest type come from sources
                that cover the whole continent: the obvious United States products (TreeMap, NLCD,
                PAD-US) stop at the border, and British Columbia alone holds 8% of the records. No
                continental map of tree species exists, so the host trees join the two national
                forest inventories, and the forest type joins North America's land cover map to a
                global one where it stops.
              </p>
              <Table
                head={["Group", "Predictors", "Source"]}
                rows={[
                  [
                    "Climate",
                    "bio1–bio19: annual and seasonal temperature and precipitation, 1970–2000",
                    <DatasetLink id="worldclim" />,
                  ],
                  ["Elevation", "elevation", <DatasetLink id="worldclim" />],
                  ["Terrain", "slope, roughness (derived from elevation on the grid)", <Ext href="https://rspatial.github.io/terra/reference/terrain.html">terra::terrain</Ext>],
                  ["Soil, 0–5 cm", "pH, organic carbon, total nitrogen, clay, sand, cation exchange capacity", <DatasetLink id="soilgrids" />],
                  [
                    "Land cover",
                    "fraction of each cell under trees, shrubs, grass, wetland, open water, built-up",
                    <DatasetLink id="worldcover" />,
                  ],
                  [
                    "Host trees",
                    "share of a cell's trees that are each of 19 host genera (pine, oak, spruce, fir, Douglas-fir, hemlock, birch, poplar, beech, larch, chestnut, tanoak, hickory, alder, willow, basswood, hornbeam, hophornbeam, madrone), and the share that are conifers",
                    <span>
                      <DatasetLink id="bigmap" /> (lower 48), <DatasetLink id="nfi" /> (Canada)
                    </span>,
                  ],
                  [
                    "Host trees: more genera",
                    "share of a cell's trees that are each of 10 more genera (maple, ash, elm, juniper, cedar, tulip tree, cherry, sweetgum, sycamore, black locust), over the same trees as the host genera; maple, ash and elm host mycorrhizal, decay and parasitic fungi alike",
                    <span>
                      <DatasetLink id="bigmap" /> (lower 48), <DatasetLink id="nfi" /> (Canada)
                    </span>,
                  ],
                  [
                    "Forest type",
                    "share of each cell under needleleaf, broadleaf and mixed forest, counted from 30 m pixels; Hawaii and the Caribbean islands from a 100 m global map, with a predictor saying which",
                    <span>
                      <DatasetLink id="nalcms" />, filled from <DatasetLink id="copernicus-lc100" />
                    </span>,
                  ],
                ]}
              />
              <p>
                The two inventories measure different things, so both are brought to one unit:{" "}
                <B>the share of a cell's trees in each genus</B>, from 0 to 1. BIGMAP maps the
                biomass of each tree species at 30 m; it is read at 250 m points and averaged, and a
                genus's share is its biomass over the biomass of all species. The Canadian inventory
                maps each species' percentage of the trees at 250 m; a genus's share is its species'
                percentages, unidentified members of the genus included, over the needleleaf and
                broadleaf groups together. A cell with no trees has a share of 0.{" "}
                <B>Alaska, Hawaii, Puerto Rico and Mexico are in neither inventory.</B> One layer's
                gap should not take ground away from every model, so there the shares are 0 and one
                more predictor says the inventories were silent: those records still train models,
                those places are still mapped, and a model can tell "no such trees" from "nobody
                mapped the trees". Hazel has no layer in either inventory and is left out. The
                further genera are shares of the same trees, filled the same way; those Canada's
                inventory does not map read 0 there. Code:{" "}
                <Ext href={`${GITHUB_URL}/blob/main/R/hosts.R`}>R/hosts.R</Ext>.
              </p>
              <p>
                Each source is cropped to the region before it is reprojected, then brought onto
                the grid by <B>averaging</B> the source cells each grid cell covers, never by
                interpolation, which reads only the four source cells nearest a cell's centre and
                leaves the cell empty if any of them is: measured at the records, that had cost
                soil 10,321 records against 117. Land cells still empty afterwards, along the coast
                mostly, are filled from the cells around them up to 10 km away, where land is
                wherever the land-cover layer has data. Sea level is filled as 0 before slope is
                computed; without that, every coastal cell came out empty and 10.7% of records
                were silently dropped. The build is{" "}
                <Ext href={`${GITHUB_URL}/blob/main/R/layers.R`}>R/layers.R</Ext>.
              </p>
            </Section>

            <Section id="background" title="Sites and effort">
              <p>
                A model compares where a species was found with where it could have been found.
                The choice of that comparison decides what the model learns.
              </p>
              <p>
                Six states and provinces hold 61% of MycoMap's records, and Indiana alone holds 12%.
                Against random points across the continent, almost every fungus would appear to love
                Indiana's climate, because that is where the sequencing happened. So Atlas compares
                each species with <B>the other places people collected and sequenced fungi</B>{" "}
                (a target group; Phillips et al. 2009), and asks a better question: given that people
                collected here, was this species among what they found?
              </p>
              <ul className="list-disc space-y-1 pl-5">
                <li>
                  <B>Survey sites.</B> Every record is gathered into a site. Places with records are
                  thinned by distance, busiest first, so no two sites are closer than 5 km, and every
                  other record joins its nearest site. The spacing is in kilometres, not cells, so a
                  foray is one site on the 1 km grid just as on the 5 km one.
                </li>
                <li>
                  <B>Detection or not.</B> For each species, a site is a detection when any of its
                  records is that species, and a non-detection otherwise. Both are counted once per
                  site. An earlier version counted presences once per cell but the comparison once
                  per record, so a wood collected a hundred times counted a hundred times against
                  every species found there, and the best-surveyed ground looked worse than it was.
                </li>
                <li>
                  <B>Effort as a predictor.</B> How hard a site was worked goes into the boosted
                  trees and the random forest, and is held at one level, the median of the species' detection sites, whenever a
                  map is drawn or scored. Effort is the log of the site's records, with the
                  species' own records <B>counted once</B> however many there are, or a fungus
                  collected a hundred times in one wood would make that wood look well surveyed by
                  being there. Effort explains what effort explains, and the map shows the rest
                  (Warton, Renner &amp; Ramp 2013; Fithian et al. 2015). Maxent is fitted without
                  it: measured twice on 150-odd species, Maxent scored better without effort (+0.02
                  blocked AUC, Boyce unchanged), while the random forest did markedly worse
                  without it. Because held-out sites carry the same collecting bias, that was
                  checked where the truth is known: on 99 simulated species with a known habitat,
                  collected with MycoMap's real pattern of effort, Maxent without effort ranked
                  the true habitat best (Spearman ρ 0.727), and effort as a predictor, an offset
                  or weights made it slightly worse (0.70–0.71). Effort still decides where every
                  null model draws its sites.
                </li>
                <li>
                  Sites are drawn only from the <B>accessible area</B>, the species' own sites
                  buffered by 500 km. A fungus is not absent from Yukon because nobody looked there.
                </li>
                <li>
                  The random seed comes from the record-set fingerprint, so the same records always
                  draw the same sites and folds.
                </li>
              </ul>
              <p>
                Code: <Ext href={`${GITHUB_URL}/blob/main/R/sites.R`}>R/sites.R</Ext> and{" "}
                <Ext href={`${GITHUB_URL}/blob/main/R/background.R`}>R/background.R</Ext>.
              </p>
            </Section>

            <Section id="selection" title="Choosing predictors">
              <p>
                Sixty-seven predictors is a lot of rope for a taxon with forty records, and the
                bioclim variables are near-copies of one another. For Maxent, correlated predictors
                are pruned before fitting:
              </p>
              <ol className="list-decimal space-y-1 pl-5">
                <li>
                  Correlation is measured <B>on the non-detection sites</B>, which describe the
                  environment available to the species. Forty detections cannot estimate a
                  correlation matrix.
                </li>
                <li>
                  Of any pair with |r| ≥ 0.7, the one earlier in a fixed <B>ecological order</B>{" "}
                  survives: soil pH first, among the strongest known drivers of where fungi occur
                  (Tedersoo et al. 2014), then moisture, temperature, cover, the rest of the soil,
                  and terrain. When two variables are interchangeable, the one a mycologist would
                  name is kept, and the response curves stay readable.
                </li>
                <li>
                  Where the host trees go depends on the fungus. Its genus is looked up in
                  FungalTraits (Põlme et al. 2020): for an <B>ectomycorrhizal</B> genus, which
                  cannot fruit without its partner tree, the host trees come straight after soil pH;
                  for every other guild, and for genera FungalTraits does not list, they come after
                  temperature and before land cover. Each model records the guild and the order it
                  was given.
                </li>
                <li>
                  The trees have an <B>allowance</B>: a third of an ectomycorrhizal fungus's
                  predictors, a fifth of any other's, the further genera included; they come after
                  the 19 host genera. The host trees are barely correlated with one another, so
                  without it a fungus with forty sites spent its ten predictors on soil pH and nine
                  trees, and had no climate at all. The ones kept are the conifer share, then elm
                  wherever it is at least 1% of the region's trees, then the commonest trees of the
                  region, judged on the non-detection sites, never on the detections.
                </li>
                <li>
                  The count is capped at about <B>one predictor per four detection sites</B>.
                </li>
                <li>
                  Effort is not a Maxent predictor; the two tree models get it, never pruned and
                  never counted against the cap. Effort also decides where the null tests place
                  their simulated detections, at busier sites more often, for every model.
                </li>
              </ol>
              <p>
                A sweep over 153 taxa, each scored against itself on shared folds, set the ratio.
                Removing the cap cost 0.089 ± 0.033 of Boyce for taxa with 20–29 cells and
                0.070 ± 0.027 at 30–49, while AUC moved by only 0.016. One predictor per two was
                worse; one per three and one per six were within noise. Above about 100 cells the
                cap stops binding.
              </p>
              <p>
                The two tree models get all 69 predictors, in any order; Maxent is never given the
                two that only say which source described a cell. Trees are not confused by correlated
                inputs the way a regression is, and in the benchmark boosted trees did worse when
                restricted to Maxent's list (−0.011 ± 0.003 AUC).
              </p>
            </Section>

            <Section id="models" title="The models">
              <p>
                A taxon with 20 or more sites is fitted up to three ways, from the same sites, on
                the same folds; only the learner differs. A taxon with 3 to 19 sites gets the
                ensemble of small models described under{" "}
                <a href="#thresholds" className="text-myco-green hover:underline">
                  how much data a map needs
                </a>
                . None is right by default: where the models agree, the pattern is in the records;
                where they part, the map is saying more about the model than the fungus.
              </p>
              <Table
                head={["Model", "Package", "Settings (tuned ones in bold)"]}
                rows={[
                  [
                    <B>Maxent</B>,
                    <Ext href="https://github.com/mrmaxent/maxnet">maxnet</Ext>,
                    <>
                      <B>Feature classes</B> linear+quadratic or linear+quadratic+hinge;{" "}
                      <B>regularisation multiplier</B> 0.25, 0.5, 1, 2 or 4 (as ENMeval tunes them);
                      pruned predictors; cloglog output, clamped outside the training range.
                    </>,
                  ],
                  [
                    <B>Boosted trees</B>,
                    <Ext href="https://github.com/dmlc/xgboost">xgboost</Ext>,
                    <>
                      <B>Tree depth</B> 2, 3 or 5, with the <B>tree count</B> by early stopping;
                      learning rate 0.05, min child weight 5, row sample 0.75, column sample 0.8;
                      detections and non-detections weighted equally. Fitted only from 50 detection
                      sites.
                    </>,
                  ],
                  [
                    <B>Random forest</B>,
                    <Ext href="https://github.com/imbs-hl/ranger">ranger</Ext>,
                    <>
                      250 probability trees, each grown on as many non-detection sites as
                      detections, drawn afresh per tree (down-sampling; Valavi et al. 2021);{" "}
                      <B>predictors tried at each split</B> 2, √p or p/3.
                    </>,
                  ],
                ]}
              />
              <p>
                Settings are chosen by <B>nested spatial cross-validation</B>: for each held-out
                region, the candidates are compared on inner spatial folds of the other regions
                only, so the choice never sees the ground it is scored on. The final model is tuned
                the same way on all the folds.
              </p>
              <p>
                No model is used to prepare a layer or pick records for another; each learns
                directly from the training table.
              </p>
              <p>
                <B>The combined map.</B> When at least two of a taxon's models pass their null
                test, they are averaged into one map: each is ranked over the ground where it
                applies, and the ranks are averaged, each model weighted by how far its blocked
                AUC is above chance (AUC − 0.5). Beside it is a <B>disagreement</B> layer, the
                weighted spread of the models' ranks at each place: clear where they agree,
                darkest where two put the same ground at opposite ends. Code:{" "}
                <Ext href={`${GITHUB_URL}/blob/main/R/ensemble.R`}>R/ensemble.R</Ext>.
              </p>
              <p>
                Benchmark on the draft grid, 268 taxa with 50+ presence cells, paired against
                Maxent: the random forest gained <B>+0.020 ± 0.002 AUC</B> and{" "}
                <B>+0.131 ± 0.010 Boyce</B> and had the best AUC for 54% of taxa. Boosted trees tied
                Maxent (−0.002 AUC). Extending the benchmark to 20 cells (475 taxa) showed boosted
                trees ranking ground backwards on sparse taxa (Boyce 0.35 below Maxent at 20–29
                cells), which is why they stop at 50. The forest never did worse than Maxent in any
                band. Details are on the{" "}
                <Link href="/models" className="text-myco-green hover:underline">
                  Models page
                </Link>
                .
              </p>
            </Section>

            <Section id="evaluation" title="Evaluation">
              <p>
                Collections come in clusters: one foray can yield thirty from a single wood. A random
                hold-out leaves near neighbours on both sides and reports only that the model can
                interpolate 200 m (Roberts et al. 2017). Instead the continent is cut into square
                blocks, the blocks are dealt into <B>five folds</B>, and each model is scored on whole
                blocks it was not trained on.
              </p>
              <p>
                <B>Block size comes from the species.</B>{" "}
                <Ext href="https://github.com/rvalavi/blockCV">blockCV</Ext> fits a variogram to its
                detections and non-detections; beyond that range two sites say little about each
                other, so a block that wide keeps the held-out region honest (Valavi et al. 2019).
                The size is held between 50 and 300 km: below 50 a foray's cluster could straddle a
                boundary, above 300 a 500 km accessible area holds too few blocks. Widespread
                species usually reach the 300 km ceiling. The autocorrelation of the predictors
                themselves was measured too, and over a continent it runs to thousands of
                kilometres for climate, which would leave no blocks at all. Blocks holding
                detections are dealt first, spread evenly, so no fold is left with nothing to score.
              </p>
              <p>
                <B>Blocked AUC</B> is how well a map separates the sites where this fungus was found
                from the other surveyed sites; 0.5 is chance. It is comparative, not absolute: a
                generalist that grows wherever people look scores near 0.5 by construction, and that
                is the honest answer.
              </p>
              <p>
                <B>Boyce</B> (Hirzel et al. 2006) slides a window across the predicted range and
                asks whether higher-rated ground holds proportionally more held-out records. It is
                the rank correlation of that ratio with suitability: 1 is consistent, 0 no better
                than the background, negative upside down. Atlas uses 100 windows each a tenth of
                the range wide, and computes it once over the held-out scores of every fold
                together: a species with twenty sites leaves four detections in a fold, too few for
                an index of its own. It is still unsteady below about 50 detections.
              </p>
              <p>
                <B>Null models.</B> A score alone cannot say whether a map knows anything: where
                collecting is patchy and clustered, even a made-up species can score well above 0.5.
                So every model is refitted on <B>null species that keep this species' clustering</B>:
                its own detection sites, rotated by one random angle and moved together onto another
                surveyed place (busier places more often), each point then snapped to a surveyed
                site (Raes &amp; ter Steege 2007; Hijmans 2012 on spatial sorting bias). The species
                and its nulls go through exactly one procedure, the model's untuned settings, on the
                same folds: settings tuned on the real finds and then handed to the nulls would tilt
                the test towards the species. Up to 99 nulls are drawn, and the test stops once 5 have
                done as well as the map (Besag &amp; Clifford 1991), which gives the same verdict at a
                fraction of the cost for maps that fail. A map <B>passes</B> when its blocked AUC
                beats the nulls (p ≤ 0.05) and its Boyce index is above zero.
              </p>
              <p>
                The design was chosen on simulated species, collected with MycoMap's real pattern of
                effort, where the answer is known. Nulls scattered site by site, as Atlas used until
                October 2026, passed 74% of species whose collections followed no habitat at all,
                against 80% of species with a real habitat: clustered collecting alone was enough to
                pass. The clustered nulls passed 2% of the habitat-free species and 26% of the real
                ones. The test is honest but strict, so a map that does not pass has not been shown
                to be wrong; it has not been shown to beat its own collecting pattern. Benjamini and
                Hochberg q-values across taxa are recorded but do not decide: with 99 nulls the
                smallest p is about 0.01, too coarse for the correction to pass anything.
              </p>
              <p>
                A larger test, registered before it ran (E1, October 2026), scored 2,840 simulated
                species. Of those whose collections followed no habitat, the shift test passed 46 of
                799 Maxent maps (5.8%) and 39 of 800 random-forest maps (4.9%), rising to 10.7% for
                Maxent from 200 or more sites, and 6 of 360 small-sample ensembles (1.7%); boosted
                trees were not tested. It passed 21% (Maxent) and 13% (random forest) of species with
                a strong habitat signal, about 3% for the ensembles, and none with a weak one. Maps
                that passed were much closer to the true habitat than the rest.
              </p>
              <p>
                Each map gets a <B>grade</B>. <B>Strong</B>: it passed. A strong map has passed a
                test that about 1 in 20 maps with no real habitat signal also pass, and that misses
                many real habitat links, so a strong grade is good evidence, not proof.{" "}
                <B>Weak</B>: not shown to beat
                clustered collecting, though it ranks held-out ground better than chance (a map from
                before the switch that passed only scattered nulls is weak too). <B>Failed</B>: no
                better than chance on held-out ground. Only strong maps are used anywhere:
                Explore, the states a species is likely or possibly in, the combined map, and the
                sitemap. Weak and failed maps are drawn faint on their taxon page, hidden from the Maps
                list unless asked for, and left out of anything mycomap.org reads from a release.
                mycomap.org's species page does show a weak map, faint, when the species has no
                strong one.
              </p>
            </Section>

            <Section id="stood-up" title="How the maps stood up">
              <p>
                Every day, records first validated by DNA that day are scored on the map that was live
                when the day began. Atlas trains only on validated records, so none of them can have
                taught that map anything. Each find gets the rank of its own cell on the map a visitor
                sees: the share of the map&rsquo;s ground it beats, from 0 to 1. By chance, half of
                the finds would land in the top half and a tenth in the top tenth. A find on ground
                the map cannot vouch for (outside its area of applicability) or beyond its 500 km
                reach gets no rank and is counted apart: many such finds would mean the maps are
                drawn too narrowly.
              </p>
              <p>
                <B>The caveat.</B> {TRACKER_CAVEAT} &ldquo;Beat effort&rdquo; reads each find&rsquo;s
                map at the cells where every other species&rsquo; finds landed in the same days, and
                asks how many of those cells the find outranks: 50% is no better than knowing where
                people look. Several finds of one species in one 5 km cell count as one place, so one
                foray cannot fill a row. Maps from before the October 2026 rebuild were graded by the
                old test, which clustered collecting alone could pass, and are kept in a table of
                their own.
              </p>
              <StoodUp />
            </Section>

            <Section id="thresholds" title="How much data a map needs">
              <p>
                The three full models need <B>at least 20 detection sites</B>, in{" "}
                <B>at least 5 blocks</B> so that every fold has something to score; boosted trees
                need 50, and below that the ensemble described next takes their place. On 120 taxa
                with 20 to 99 sites, boosted trees ranked ground worse than Maxent below 50 sites
                however they were set up, simple trees and slow learning included, while the
                ensemble matched Maxent's AUC and beat its Boyce index in every band. Record counts
                mislead: <Sci>Lysurus mokusin</Sci> has 105 records from 4 distinct places — one
                urban population, collected over and over.
              </p>
              <p>
                A taxon with <B>3 to 19 sites</B> gets one map instead (one with 20 to 49 gets it as
                its middle map), an{" "}
                <B>ensemble of small models</B> (Breiner et al. 2015). Every pair of its first ten
                predictors, in the same ecological order Maxent uses, gets a small regression of its
                own: the two variables and their squares, and effort, penalised so that a handful of
                detections cannot push it to certainty. Each small model is scored on blocks held
                out inside the taxon's sites, and the map averages them weighted by how well each
                did there; one no better than chance has no say. These taxa are scored on three
                folds of 100 km blocks rather than five of up to 300 km: few sites are rarely
                spread over five large blocks.
              </p>
              <p>
                How few sites can carry a map was measured, not assumed. Well-recorded fungi (40
                sites or more, 118 of them) were cut down to a few sites and fitted, and every map
                was scored on all the sites held out. At 8 sites the ensemble's Boyce index stayed
                within 0.04 of what all the sites gave it; at 5, half the maps still showed clear
                skill and 7% were no better than chance; at 3, 40% and 8%. Maxent fell apart below 20 on the same
                test, and a random forest cannot be fitted at 5. So every ensemble map from{" "}
                <B>3 sites</B> up is drawn, faint when it fails its null test.
              </p>
              <p>
                A taxon's own null test cannot vouch for so few sites. Its made-up species score
                so variously (their AUC spreads by 0.25 at 3 or 4 sites, 0.18 at 5 to 7, 0.10 at 16
                to 19) that even a sound map rarely beats them: in the first full build 4%
                of the ensembles from 3 or 4 sites passed, fewer than chance alone lets through,
                and 40% of those from 16 to 19. So a small-model map that fails is labelled{" "}
                <B>too few sites to tell</B>, and drawn faint: a hint about where to look, not a
                finding. The study above measured how often maps of a given size had clear skill,
                but on common, widespread fungi thinned at random; a taxon with a handful of sites
                is usually rare or known from one region, so that rate is not offered as
                reassurance for it.
              </p>
              <p>
                Below 3 sites a taxon is a survey target: every sequenced collection from a new
                place brings its map closer. On the draft grid, 1,274 taxa have 20 or more sites,
                3,340 have 5 to 19 and 2,219 have 3 or 4. Clearing a line does not mean a map is
                trusted.
              </p>
            </Section>

            <Section id="maps" title="Drawing the maps">
              <p>
                Each model predicts every cell in the accessible area. The map is drawn in whole
                50 km blocks of one fixed grid: a block is drawn only when its whole 50 km square lies
                inside the accessible area. So colour stops at a stepped edge within 500 km of the
                nearest record: the map makes its claim only on the ground it was fitted on.
              </p>
              <p>
                <B>The full view.</B> A strong or weak map is also predicted over the whole of North America,
                at the same 5 km cells, and its taxon page can show that instead ("Everywhere
                conditions resemble its known sites"). Inside the 500 km area it is the default map
                exactly. Beyond it each cell is placed on the same colour scale (its suitability
                ranked against the cells inside the area of applicability) and is hatched where its
                conditions are unlike any training site, which far from the records is most of the
                continent. It shows <B>potential, not range</B>: the model learned where the taxon was
                found against where people collected other fungi, so beyond the survey it cannot
                tell ground nobody looked at from ground searched without a find. A weak map's full
                view is drawn faint, as the weak map is, and claims nothing; it is the picture only,
                while a strong map's also comes as rasters in the Zenodo models version. Failed maps
                are not drawn beyond their reach. The combined map has a full view too, once every
                model in it has one: inside the 500 km area it is the combined map exactly, and
                beyond it each model places a cell on its own scale, as its own full view does, and
                the models are averaged with the same weights; it is hatched where no model's
                conditions resemble the place. Everything else on the site (state verdicts, Here,
                the location prior, the one map an app is given) reads the default maps.
              </p>
              <p>
                <B>Where a map applies.</B> Parts of a 500 km circle hold conditions no survey site
                has (high Arctic, desert, mountain tops), and there a model has learned nothing:
                Maxent clamps its features and trees hold their edge values, so the map would show a
                confident colour resting on no data. Each map therefore has an{" "}
                <B>area of applicability</B> (Meyer &amp; Pebesma 2021): a place's dissimilarity is
                its distance to the nearest training site, with predictors standardised and weighted
                by how much the model used each one on held-out ground, over the mean distance
                between training sites. A place less like the training data than any held-out site
                was in cross-validation is outside, and is hatched grey rather than coloured. The
                dissimilarity is kept as a layer of its own. Code:{" "}
                <Ext href={`${GITHUB_URL}/blob/main/R/aoa.R`}>R/aoa.R</Ext>.
              </p>
              <p>
                The models put their scores on different scales (on{" "}
                <Sci>Pluteus petasatus</Sci>, Maxent spans 0.03–1.00 and boosted trees 0.27–0.63), so
                each map is <B>coloured by rank</B>, taken on the equal-area grid over the ground
                inside its area of applicability. The darkest green is the tenth of that ground the
                model rates highest. The stored rasters keep the raw values. Maps are reprojected to
                Web Mercator for display; collections are drawn as 0.1° cells.
              </p>
              <p>
                Explore reads the same ranks, averaged over 20 km cells, so a place outside a map's
                area of applicability is never listed for it. The same ranks, the low half included
                and unranked where the maps cannot judge, are published as a{" "}
                <B>location prior</B> (on the Data page) for programs that weigh a photo
                identification by where it was taken.
              </p>
              <p>
                Because every map has a darkest tenth, colour alone cannot show a map that knows
                nothing. So <B>how strongly a map is drawn follows its null test</B>: a weak or
                failed map starts faint (25% opacity), a strong one that barely passed at 47%, and
                one far above its nulls (its AUC five standard deviations above theirs) at full
                strength (80%). The slider under each map moves it either way.
              </p>
            </Section>

            <Section id="reproducibility" title="Reproducibility">
              <ul className="list-disc space-y-1 pl-5">
                <li>
                  A model is current only while its record-set fingerprint <B>and</B> its settings
                  match. The settings include a hash of every layer build, so a rebuilt layer
                  refits everything.
                </li>
                <li>
                  Only the release container publishes: one image pinned by digest, with R packages
                  from a dated snapshot. Anyone can run the same image.
                </li>
                <li>
                  A release stores every file once by its SHA-256 and records the code commit,
                  package versions, layer builds and pull fingerprint. Rolling back is one pointer.
                </li>
                <li>
                  Everything is tested, including simulation tests that plant a species with a
                  known response on a synthetic landscape and check the fit recovers it.
                </li>
              </ul>
            </Section>

            <Section id="limits" title="What the maps are not">
              <p>
                They are <B>habitat suitability, not occurrence</B>: a high value means a place
                resembles where the species has been found, not that it is there. Which trees grow
                where comes from two national forest inventories, so it stops at their borders: in
                Alaska, Hawaii, Puerto Rico and Mexico the models know the climate and the soil but
                not the trees. The inventories are
                themselves models, from 2011 (Canada) and 2018 (United States), and the maps use
                them at a genus level that cannot tell one oak from another; a layer of single tree
                species is being tested. Climate is a 1970–2000 average: the 1991–2020 normals
                ranked ground no better on 122 taxa and would have cost every island taxon its
                sites. And the maps can only be as good as where people have collected and
                sequenced.
              </p>
            </Section>

            <Section id="next" title="What comes next">
              <ul className="list-disc space-y-1 pl-5">
                <li>1 km releases, recomputed regularly on remote workers as records arrive.</li>
                <li>Downloads of every intermediate product (see <Link href="/sources" className="text-myco-green hover:underline">Data and sources</Link>).</li>
                <li>Phase 2: MycoMap's own eDNA and GlobalFungi — the only non-detection data — and lower-weighted unassessed records.</li>
                <li>Conservation metrics for mycomap.org, and a geographic prior for MycoMap Vision.</li>
              </ul>
            </Section>

            <Section id="cite" title="Cite and contribute">
              <p>
                Cite the release you used: every taxon page gives a citation with the release
                id, and the id, date, code commit and record fingerprint are in{" "}
                <Link href="/developers#getStatus" className="text-myco-green hover:underline">
                  /api/status
                </Link>
                . Cite the datasets and packages behind it from{" "}
                <Link href="/sources" className="text-myco-green hover:underline">
                  Data and sources
                </Link>
                .
              </p>
              <p>
                The maps and rasters are CC BY-SA 4.0; the code is GPL-3.0-or-later. Issues, method
                critiques and pull requests are welcome;
                the fastest way to improve a map is to collect and sequence more of that species
                through{" "}
                <Ext href="https://mycomap.org/network">MycoMap's free sequencing network</Ext>.
              </p>
              <a
                href={GITHUB_URL}
                className="inline-flex items-center gap-2 rounded-md border border-[#A87146]/20 px-3 py-2 text-sm font-medium text-[#4a3728] hover:border-myco-green hover:text-myco-green"
              >
                <GithubMark /> BiodiverseLabs/mycomap-atlas <ArrowUpRight className="h-3.5 w-3.5" />
              </a>
            </Section>
          </div>
        </div>
      </div>
    </>
  );
}
