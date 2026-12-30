// The species' pages on MycoMap's other sites, for the line of links under a
// taxon's name. mycomap.org says which exist (GET /api/species-links, open to
// any site). Links only: nothing here reaches a map, a count or a model. When
// mycomap.org has no such species or can't answer, there are no links.

const ENDPOINT = "https://mycomap.org/api/species-links";
const TIMEOUT_MS = 8000;

export interface Elsewhere {
  /** The name's page in MycoMap Library, with its original description. */
  library: string | null;
  /** The DataMine tab of the species' page on mycomap.org. */
  dataMine: string | null;
}

const NOWHERE: Elsewhere = { library: null, dataMine: null };

/** An address on one of these sites, or null for anything else. */
function pageOn(hosts: string[], value: unknown): string | null {
  if (typeof value !== "string" || !URL.canParse(value)) return null;
  const url = new URL(value);
  return url.protocol === "https:" && hosts.includes(url.hostname) ? url.href : null;
}

export function readElsewhere(answer: unknown): Elsewhere {
  if (!answer || typeof answer !== "object") return NOWHERE;
  const { libraryUrl, dataMineUrl } = answer as Record<string, unknown>;
  return {
    library: pageOn(["library.mycomap.org"], libraryUrl),
    dataMine: pageOn(["mycomap.org", "datamine.mycomap.org"], dataMineUrl),
  };
}

/**
 * Asks mycomap.org about one name, and sends nothing else: no cookie, and not
 * the page it came from. A name it doesn't have (404) has no links; any other
 * failure throws, so the answer isn't kept.
 */
export async function getElsewhere(name: string, ask: typeof fetch = fetch): Promise<Elsewhere> {
  const res = await ask(`${ENDPOINT}?name=${encodeURIComponent(name)}`, {
    credentials: "omit",
    referrerPolicy: "no-referrer",
    signal: AbortSignal.timeout(TIMEOUT_MS),
  });
  if (res.status === 404) return NOWHERE;
  if (!res.ok) throw new Error(`mycomap.org answered ${res.status}`);
  return readElsewhere(await res.json());
}
