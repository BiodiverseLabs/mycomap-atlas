import { test } from "node:test";
import assert from "node:assert/strict";

import { getElsewhere, readElsewhere } from "./elsewhere.ts";

const LIBRARY = "https://library.mycomap.org/names/339284";
const DATAMINE = "https://mycomap.org/species/Simocybe%20serrulata?tab=datamine";
const nowhere = { library: null, dataMine: null };

function answering(status: number, body: unknown) {
  const asked: { url: string; init?: RequestInit }[] = [];
  const ask = (async (url: string, init?: RequestInit) => {
    asked.push({ url, init });
    return new Response(typeof body === "string" ? body : JSON.stringify(body), { status });
  }) as typeof fetch;
  return { ask, asked };
}

test("a species links to the pages mycomap.org says it has, and to no others", () => {
  assert.deepEqual(readElsewhere({ libraryUrl: LIBRARY, dataMineUrl: DATAMINE }), { library: LIBRARY, dataMine: DATAMINE });
  assert.deepEqual(readElsewhere({ libraryUrl: LIBRARY, dataMineUrl: null }), { library: LIBRARY, dataMine: null });
  for (const nothing of [null, undefined, "x", {}, { libraryUrl: 7 }]) assert.deepEqual(readElsewhere(nothing), nowhere);
});

test("only https addresses of MycoMap's own sites become links", () => {
  for (const url of ["javascript:alert(1)", "http://library.mycomap.org/names/1", "https://library.mycomap.org.example.com/", "/names/1", ""]) {
    assert.deepEqual(readElsewhere({ libraryUrl: url, dataMineUrl: url }), nowhere, url);
  }
});

test("mycomap.org is sent the name and nothing about the visitor", async () => {
  const { ask, asked } = answering(200, { libraryUrl: LIBRARY, dataMineUrl: DATAMINE });
  assert.deepEqual(await getElsewhere("Mycena sp. 'IN10'", ask), { library: LIBRARY, dataMine: DATAMINE });
  assert.equal(asked.length, 1);
  assert.equal(asked[0].url, "https://mycomap.org/api/species-links?name=Mycena%20sp.%20'IN10'");
  assert.equal(asked[0].init?.credentials, "omit");
  assert.equal(asked[0].init?.referrerPolicy, "no-referrer");
  assert.ok(asked[0].init?.signal, "it gives up after a while");
});

test("an unknown name has no links, and a failure is not kept as an answer", async () => {
  // Before mycomap.org has the address, it answers 404 with a web page.
  assert.deepEqual(await getElsewhere("Nothing here", answering(404, "<!doctype html>").ask), nowhere);
  await assert.rejects(getElsewhere("Simocybe serrulata", answering(503, {}).ask));
  await assert.rejects(getElsewhere("Simocybe serrulata", answering(200, "<!doctype html>").ask));
});
