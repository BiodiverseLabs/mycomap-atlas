import { test } from "node:test";
import assert from "node:assert/strict";

import {
  REACH_KM,
  combinedFullViewNote,
  combinedFullViewReason,
  fullGround,
  hasFullView,
  mapOverlay,
  openingView,
  showsGroundToggle,
} from "./mapView.ts";

// The coloured ground of Rhodotus reticeps: five collections from Missouri to
// Quebec, on a raster that covers the world.
const rhodotus = [
  { lat: 37.1, lng: -92.3 },
  { lat: 36.8, lng: -90.9 },
  { lat: 38.0, lng: -86.5 },
  { lat: 37.7, lng: -86.2 },
  { lat: 46.1, lng: -73.2 },
];
const world = { south: -60, west: -180, north: 85, east: 180 };

const kmPerDegree = 111.32;

test("a map opens on its collections, not on the whole raster", () => {
  const [[south, west], [north, east]] = openingView(rhodotus, world)!;
  // Comfortably within the continent: nothing like the 145° x 360° raster.
  assert.ok(north - south < 25, `spans ${north - south}° of latitude`);
  assert.ok(east - west < 45, `spans ${east - west}° of longitude`);
});

test("every collection sits inside the opening view with the colour's full reach around it", () => {
  const [[south, west], [north, east]] = openingView(rhodotus, world)!;
  const reach = REACH_KM / kmPerDegree;
  for (const p of rhodotus) {
    assert.ok(p.lat - south >= reach - 1e-9 && north - p.lat >= reach - 1e-9, `lat ${p.lat}`);
    // A degree of longitude is shorter than one of latitude away from the equator.
    assert.ok(p.lng - west >= reach && east - p.lng >= reach, `lng ${p.lng}`);
  }
});

test("a single collection still gets a region around it, not a point", () => {
  const [[south, west], [north, east]] = openingView([{ lat: 40, lng: -100 }])!;
  assert.ok(north - south > 8);
  assert.ok(east - west > 8);
});

test("the view stays inside the raster, where all the colour is", () => {
  const raster = { south: 35, west: -95, north: 50, east: -70 };
  const [[south, west], [north, east]] = openingView(rhodotus, raster)!;
  assert.deepEqual([south, west, north, east], [35, -95, 50, -70]);
});

test("a raster that misses the collections does not move the view off them", () => {
  const elsewhere = { south: -40, west: 100, north: -10, east: 150 };
  const [[south, west], [north, east]] = openingView(rhodotus, elsewhere)!;
  assert.ok(south < 37 && north > 46 && west < -92 && east > -73);
});

test("with no collections the map opens on its raster, and with neither it stays put", () => {
  assert.deepEqual(openingView([], world), [[-60, -180], [85, 180]]);
  assert.equal(openingView([], null), null);
  assert.equal(openingView([{ lat: Number.NaN, lng: 0 }]), null);
});

test("far-north collections never push the view past where the map can draw", () => {
  const [[, west], [north, east]] = openingView([{ lat: 83, lng: -40 }])!;
  assert.ok(north <= 85);
  assert.ok(Number.isFinite(west) && Number.isFinite(east));
});

// A strong map: its default map within reach, and a full view of the continent.
const strong = {
  bounds: { south: 30, west: -100, north: 50, east: -70 },
  full_map: { bounds: { south: 14, west: -170, north: 72, east: -52 } },
};
// A weak map: no full view, because it makes no claim beyond its reach.
const weak = { bounds: { south: 30, west: -100, north: 50, east: -70 } };

test("a map shows its 500 km view unless the full view is asked for", () => {
  assert.deepEqual(mapOverlay(strong, "accessible"), { view: "accessible", bounds: [[30, -100], [50, -70]] });
  assert.deepEqual(mapOverlay(strong, "full"), { view: "full", bounds: [[14, -170], [72, -52]] });
});

test("a map with no full view stays within its reach (a failed one, or one fitted before full views)", () => {
  assert.equal(hasFullView(strong), true);
  assert.equal(hasFullView(weak), false);
  assert.equal(hasFullView(null), false);
  assert.deepEqual(mapOverlay(weak, "full"), { view: "accessible", bounds: [[30, -100], [50, -70]] });
});

test("a model with no map draws nothing in either view", () => {
  assert.equal(mapOverlay(null, "full"), null);
  assert.equal(mapOverlay({}, "accessible"), null);
});


// Morchella diminutiva on 2026-12-10: one map, weak, drawn, fitted 11/18,
// before weak maps got full views. The toggle was hidden; the page now offers
// it, and the map says it is not drawn beyond 500 km yet.
test("the ground toggle shows for any drawn map that did not fail, while the site publishes full views", () => {
  const oldWeak = { drawn: true, failed: false, full: false };
  assert.equal(showsGroundToggle([oldWeak], true), true);
  // A failed map never gets a full view: no toggle for it alone.
  assert.equal(showsGroundToggle([{ drawn: true, failed: true, full: false }], true), false);
  // Nothing drawn (withheld, or not fitted): no toggle.
  assert.equal(showsGroundToggle([{ drawn: false, failed: false, full: false }], true), false);
  assert.equal(showsGroundToggle([], true), false);
  // While the site does not publish full views, only a map that has one
  // (none does then: the API leaves full_map out) brings the toggle.
  assert.equal(showsGroundToggle([oldWeak], false), false);
});

test("the combined map's full view alone brings the toggle", () => {
  const models = [
    { drawn: true, failed: true, full: false },
    { drawn: true, failed: true, full: false },
  ];
  assert.equal(showsGroundToggle([...models, { drawn: true, failed: false, full: true }], false), true);
});

test("the full ground covers every full view on the page, the combined map's included", () => {
  const combined = { bounds: weak.bounds, full_map: { bounds: { south: 20, west: -175, north: 70, east: -50 } } };
  assert.equal(fullGround([weak, null]), null);
  assert.deepEqual(fullGround([combined]), [[20, -175], [70, -50]]);
  assert.deepEqual(fullGround([strong, weak, combined]), [[14, -175], [72, -50]]);
  // A combined map lays its full view over its own full bounds.
  assert.deepEqual(mapOverlay(combined, "full"), { view: "full", bounds: [[20, -175], [70, -50]] });
  assert.deepEqual(mapOverlay(combined, "accessible"), { view: "accessible", bounds: [[30, -100], [50, -70]] });
});

// Hygrophorus sp. 'purpurascens-PNW04' on 2026-12-13: all three models had
// full views, and the combined map waited only for the release to be
// finished. The note said it waited for its models.
test("a combined map whose models all have full views waits for the next rebuild, not for them", () => {
  const note = combinedFullViewNote([]);
  assert.match(note, /next rebuild of the maps/);
  assert.doesNotMatch(note, /fit/);
});

test("a combined map with a model lacking a full view names the model it waits for", () => {
  assert.match(combinedFullViewNote(["Random forest"]), /waits for the next fit of Random forest, which has none yet/);
  assert.match(
    combinedFullViewNote(["Maxent", "Random forest", "Small-model ensemble"]),
    /next fit of Maxent, Random forest and Small-model ensemble, which have none yet/,
  );
  assert.doesNotMatch(combinedFullViewNote(["Maxent"]), /rebuild/);
});

// The API's 404 for ensemble.png?view=full words the same reason from the same
// file (tests/testthat/test-fullview-api.R holds it to these sentences).
test("the combined map's reason reads as the API's 404 does", () => {
  assert.equal(
    combinedFullViewReason([]),
    "every model in it has its full view, and the combined map's comes with the next rebuild of the maps",
  );
  assert.equal(
    combinedFullViewReason(["Random forest"]),
    "the combined map's full view waits for the next fit of Random forest, which has none yet",
  );
  assert.equal(
    combinedFullViewNote(["Maxent", "Random forest"]),
    "Not drawn beyond 500 km yet: the combined map's full view waits for the next fit of Maxent and Random forest, which have none yet.",
  );
});
