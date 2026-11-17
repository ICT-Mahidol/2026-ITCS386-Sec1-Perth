// Average-load test: normal traffic. 0 -> 20 VUs in 2 min, hold 20 for 10 min, 20 -> 0 in 1 min (13 min).
// For a short live demo run it with:  k6 run -e SHORT=1 average-load.js   (about 1 minute, up to 5 VUs)
import { loadCatalog, shopperJourney } from './lib/journey.js';
import { saveSummary } from './lib/summary.js';

const SHORT = __ENV.SHORT === '1';

const FULL_STAGES = [
  { duration: '2m', target: 20 },
  { duration: '10m', target: 20 },
  { duration: '1m', target: 0 },
];
const SHORT_STAGES = [
  { duration: '15s', target: 5 },
  { duration: '30s', target: 5 },
  { duration: '15s', target: 0 },
];

export const options = {
  scenarios: {
    average_load: {
      executor: 'ramping-vus',
      startVUs: 0,
      stages: SHORT ? SHORT_STAGES : FULL_STAGES,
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
  return saveSummary(SHORT ? 'average-load-short' : 'average-load', data);
}
