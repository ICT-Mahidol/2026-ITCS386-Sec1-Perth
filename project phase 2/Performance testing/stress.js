// Stress test: traffic climbing well above normal.
// Levels 10, 20, 40, 60, 80, 100 VUs; each level is reached in 1 min and held 3 min; then 100 -> 0 in 2 min (26 min).
// Each level is held long enough to read p95 and errors per level in the HTML report.
import { loadCatalog, shopperJourney } from './lib/journey.js';
import { saveSummary } from './lib/summary.js';

const LEVELS = [10, 20, 40, 60, 80, 100];
const stages = [];
for (const level of LEVELS) {
  stages.push({ duration: '1m', target: level });
  stages.push({ duration: '3m', target: level });
}
stages.push({ duration: '2m', target: 0 });

export const options = {
  scenarios: {
    stress: {
      executor: 'ramping-vus',
      startVUs: 0,
      stages,
      gracefulRampDown: '30s',
    },
  },
  thresholds: {
    http_req_duration: ['p(95)<2000'],
    http_req_failed: ['rate<0.05'],
    checks: ['rate>0.95'],
  },
};

export function setup() {
  return loadCatalog();
}

export default function (catalog) {
  shopperJourney(catalog);
}

export function handleSummary(data) {
  return saveSummary('stress', data);
}
