// Spike test: a sudden rush, like a flash sale.
// 5 VUs for 2 min, 5 -> 80 in 10 s, hold 80 for 1 min, 80 -> 5 in 10 s, then watch recovery at 5 VUs for 5 min (~8.5 min).
// "Back to normal" = after the drop, p95 < 1 s and errors < 1 % for two 30-second windows in a row (read from the HTML report).
import { loadCatalog, shopperJourney } from './lib/journey.js';
import { saveSummary } from './lib/summary.js';

export const options = {
  scenarios: {
    spike: {
      executor: 'ramping-vus',
      startVUs: 5,
      stages: [
        { duration: '2m', target: 5 },
        { duration: '10s', target: 80 },
        { duration: '1m', target: 80 },
        { duration: '10s', target: 5 },
        { duration: '5m', target: 5 },
      ],
      gracefulRampDown: '30s',
    },
  },
  thresholds: {
    http_req_duration: ['p(95)<3000'],
    http_req_failed: ['rate<0.10'],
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
  return saveSummary('spike', data);
}
