// Smoke test: 1 virtual user for 30 seconds. Run it before every bigger test to check the script works.
import { loadCatalog, shopperJourney } from './lib/journey.js';
import { saveSummary } from './lib/summary.js';

export const options = {
  vus: 1,
  duration: '30s',
  thresholds: {
    checks: ['rate>0.99'],
    http_req_failed: ['rate<0.01'],
  },
};

export function setup() {
  return loadCatalog();
}

export default function (catalog) {
  shopperJourney(catalog);
}

export function handleSummary(data) {
  return saveSummary('smoke', data);
}
