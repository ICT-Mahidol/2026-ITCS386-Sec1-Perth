// Soak test: normal traffic for a long time. 0 -> 15 VUs in 2 min, hold 15 for 60 min, 15 -> 0 in 2 min (64 min).
// Compare the first and last minutes in the HTML report to see if response time or errors get worse.
import { loadCatalog, shopperJourney } from './lib/journey.js';
import { saveSummary } from './lib/summary.js';

export const options = {
  scenarios: {
    soak: {
      executor: 'ramping-vus',
      startVUs: 0,
      stages: [
        { duration: '2m', target: 15 },
        { duration: '60m', target: 15 },
        { duration: '2m', target: 0 },
      ],
      gracefulRampDown: '30s',
    },
  },
  thresholds: {
    http_req_duration: ['p(95)<1000'],
    http_req_failed: ['rate<0.01'],
    checks: ['rate>0.99'],
  },
};

export function setup() {
  return loadCatalog();
}

export default function (catalog) {
  shopperJourney(catalog);
}

export function handleSummary(data) {
  return saveSummary('soak', data);
}
