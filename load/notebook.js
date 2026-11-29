// Typical use of one environment: people write, search and sometimes export.
// The thresholds are the service level objectives of docs/slo.md.
import http from "k6/http";
import { check, sleep } from "k6";

const BASE = __ENV.BASE_URL;
const QUERIES = ["kubernetes deployment", "bread", "thermal baths", "error budget", "garden"];

export const options = {
  // Each virtual user keeps its session cookie for the whole test, like a browser.
  noCookiesReset: true,
  scenarios: {
    writers: {
      executor: "ramping-vus",
      stages: [
        { duration: "1m", target: 4 },
        { duration: "3m", target: 8 },
        { duration: "1m", target: 0 },
      ],
    },
  },
  thresholds: {
    // Availability objective: 99.5 % of requests do not fail.
    http_req_failed: ["rate<0.005"],
    // Search latency objective: 95 % within 500 ms.
    "http_req_duration{name:search}": ["p(95)<500"],
    "http_req_duration{name:save}": ["p(95)<500"],
    checks: ["rate>0.99"],
    // A run that sends nothing must not pass.
    http_reqs: ["count>500"],
  },
};

const json = { headers: { "Content-Type": "application/json" } };

function post(path, body, name) {
  return http.post(`${BASE}${path}`, JSON.stringify(body), { ...json, tags: { name } });
}

export function setup() {
  return { password: "correct horse battery" };
}

// Module variables belong to one virtual user.
let section = null;
let round = 0;

export default function (data) {
  if (!section) {
    const email = `load-${__VU}-${Date.now()}@example.test`;
    post("/api/auth/register", { email, password: data.password }, "register");
    const notebook = post("/api/items", { kind: "notebook", title: `Load ${__VU}` }, "create").json();
    section = post("/api/items", { kind: "section", title: "Notes", parent_id: notebook.id }, "create").json().id;
  }
  round += 1;

  const page = post("/api/items", { kind: "page", title: `Note ${round}`, parent_id: section }, "create");
  check(page, { "page created": (response) => response.status === 201 });
  const content = `Notes about ${QUERIES[round % QUERIES.length]}, round ${round}.`;
  const saved = http.put(
    `${BASE}/api/pages/${page.json().id}`,
    JSON.stringify({ title: `Note ${round}`, content, base_version: 1 }),
    { ...json, tags: { name: "save" } },
  );
  check(saved, { "page saved": (response) => response.status === 200 });

  const query = encodeURIComponent(QUERIES[(round + __VU) % QUERIES.length]);
  const found = http.get(`${BASE}/api/search?q=${query}`, { tags: { name: "search" } });
  check(found, { "search answered": (response) => response.status === 200 });

  http.get(`${BASE}/api/items`, { tags: { name: "library" } });
  if (round % 10 === 0) {
    post("/api/exports", { item_id: page.json().id }, "export");
  }
  sleep(1 + Math.random() * 2);
}
