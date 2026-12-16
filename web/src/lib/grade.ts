// How much a map's null test vouches for it (R/map.R, atlas_map_grade;
// Steve, 2026-10-08). Only a strong map makes a claim anywhere; weak and
// failed maps are drawn faint on their taxon page. mycomap.org's species page
// also draws a weak map, faint, when the taxon has no strong one (Steve,
// 2026-12-10); a failed map appears nowhere else.
//
//   strong    passed against shifted nulls, which keep the taxon's clustering
//   weak      not shown to beat clustered collecting: better than chance on
//             held-out ground without passing, or a pass against scattered
//             nulls from before the switch (they passed 74% of virtual
//             species that knew nothing)
//   failed    no better than chance on held-out ground
//   untested  no null test was run

export type Grade = "strong" | "weak" | "failed" | "untested";

/** Production's null design since 2026-10-08. */
export const NULL_DESIGN = "shift";

interface Gradable {
  skill?: string;
  grade?: string;
  auc_mean?: number;
  boyce?: number;
  boyce_mean?: number;
  null?: { design?: string; observed_auc?: number; observed_boyce?: number } | null;
}

const GRADES: readonly string[] = ["strong", "weak", "failed", "untested"];

/** A model's grade: as recorded, or worked out for a fit from before grades. */
export function mapGrade(model: Gradable | null | undefined): Grade {
  if (!model) return "untested";
  if (model.grade && GRADES.includes(model.grade)) return model.grade as Grade;
  if (model.skill === "passed") return model.null?.design === NULL_DESIGN ? "strong" : "weak";
  if (model.skill !== "failed") return "untested";
  const auc = model.auc_mean ?? model.null?.observed_auc;
  const boyce = model.boyce ?? model.boyce_mean ?? model.null?.observed_boyce;
  return auc != null && auc > 0.5 && boyce != null && boyce > 0 ? "weak" : "failed";
}

/** Drawn faint: tested, and not strong. */
export function isFaint(grade: Grade): boolean {
  return grade === "weak" || grade === "failed";
}

/** The line laid over a faint map, or null for one that is not. */
export function gradeNote(grade: Grade): string | null {
  if (grade === "weak") {
    // The first sentence is what E1 measured on simulated species (2026-10-29):
    // the shift test caught at most 28% of strong habitat signals in any band,
    // and none of weak ones. The second is what E6b measured on later finds
    // (2026-10-20): weak maps ranked them no better than a map of distance to
    // the taxon's known records did.
    return "Not shown to beat clustered collecting, which is not the same as wrong: the test misses most real habitat links (on simulated species it caught fewer than 1 in 3 even of strong ones, and none of weak ones). This map does rank held-out ground better than chance, but on records found after the maps were made, maps graded like this did no better than distance to the taxon's known records: read it as a hint, not a finding.";
  }
  if (grade === "failed") return "No better than chance on held-out ground: this map says little about habitat.";
  return null;
}

/** The short verdict in the comparison table. */
export function gradeVerdict(grade: Grade): string {
  return { strong: "Passed", weak: "Not shown", failed: "No", untested: "Not tested" }[grade];
}
