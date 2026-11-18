// Saves the k6 summary of every run in results/, with the date and time in the file name.
import { textSummary } from 'https://jslib.k6.io/k6-summary/0.1.0/index.js';

export function saveSummary(testName, data) {
  const stamp = new Date(Date.now() + 7 * 60 * 60 * 1000).toISOString().slice(0, 16).replace('T', '_').replace(':', '.');
  const base = `results/${testName}-${stamp}`;
  return {
    stdout: textSummary(data, { indent: ' ', enableColors: true }),
    [`${base}.txt`]: textSummary(data, { indent: ' ', enableColors: false }),
    [`${base}.json`]: JSON.stringify(data, null, 2),
  };
}
