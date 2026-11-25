# Performance testing: results and answers

All times are Thai local time (UTC+7), taken from the k6 web-dashboard exports. Per-window numbers are from 10-second windows of those exports. A "hold" is the part of a test where the VU count stays constant. The whole-run p95 in the K6 summary also includes ramp-up, ramp-down and idle time, so it is not the same as the p95 during a hold.

## Run log

| Run | Start | End | Peak VUs | Overlapped |
|---|---|---|---|---|
| Average load (run 1) | 18 Nov 22:02:57 | 22:16:11 | 20 | none |
| Soak (run 1) | 24 Nov 23:22:16 | 25 Nov 00:26:21 | 15 | spike run 1 (23:23 to 23:32) and average load run 2 (23:34 to 23:47) |
| Spike (run 1) | 24 Nov 23:23:00 | 23:31:35 | 80 | soak run 1 (+15 VUs) |
| Average load (run 2) | 24 Nov 23:33:58 | 23:47:07 | 20 | soak run 1 (+15 VUs) |
| Spike (run 2) | 25 Nov 00:34:23 | 00:42:57 | 80 | none |
| Stress (run 1) | 25 Nov 00:44:18 | 01:10:28 | 100 | none |
| Soak (run 2) | 25 Nov 02:16:33 | 03:20:46 | 15 | none |
| Stress (run 2) | 25 Nov 03:32:56 | 03:59:03 | 100 | none |

We could not see or control other groups, so "none" means none of our own tests.

## Summary of every test (K6 summary)

| Test | Req/s | p95 (whole run) | Max | `http_req_failed` | Checks | `vus_max` | Thresholds |
|---|---|---|---|---|---|---|---|
| Average load (run 1) | 8.02 | 168 ms | 1.12 s | 0.00% | 100% | 20 | passed |
| Average load (run 2) (overlapped) | 8.01 | 265 ms | 1.78 s | 0.00% | 100% | 20 | passed |
| Stress (run 1) | 14.48 | 4.06 s | 9.11 s | 0.00% | 100% | 100 | p95 < 2 s crossed |
| Stress (run 2) | 14.87 | 3.72 s | 9.36 s | 0.00% | 100% | 100 | p95 < 2 s crossed |
| Spike (run 1) (overlapped) | 4.59 | 4.50 s | 7.69 s | 0.00% | 100% | 80 | p95 crossed |
| Spike (run 2) | 5.19 | 3.34 s | 7.50 s | 0.00% | 100% | 80 | p95 crossed |
| Soak (run 1) (overlapped) | 6.57 | 171 ms | 8.26 s | 0.00% | 100% | 15 | passed |
| Soak (run 2) | 6.68 | 135 ms | 472 ms | 0.00% | 100% | 15 | passed |

## Stress test: response time at each load level

Per-level numbers from the 180 to 190 second holds. p95 is the median of the 10-second window p95 values during the hold.

| VUs | Req/s (run 1 / run 2) | Median window p95 (run 1 / run 2) | Windows with p95 > 1 s (run 1 / run 2) | Avg response time (run 1 / run 2) |
|---|---|---|---|---|
| 10 | 4.6 / 4.6 | 129 / 126 ms | 0 of 18 / 0 of 18 | 93 / 93 ms |
| 20 | 9.2 / 9.2 | 134 / 134 ms | 0 of 18 / 0 of 18 | 95 / 97 ms |
| 40 | 17.8 / 18.0 | 410 / 324 ms | 1 of 19 / 0 of 19 | 196 / 155 ms |
| 60 | 20.2 / 20.6 | 1,697 / 1,529 ms | 18 of 18 / 18 of 18 | 892 / 826 ms |
| 80 | 19.1 / 19.6 | 3,211 / 3,035 ms | 18 of 18 / 18 of 18 | 2,112 / 2,008 ms |
| 100 | 18.4 / 19.1 | 4,981 / 4,648 ms | 18 of 18 / 18 of 18 | 3,340 / 3,143 ms |


## Concurrent-load scenario: simulating other groups testing at the same time

All groups share one server, so our tests can run while other groups are testing. To see what that does, we compare each test run alone with the same test run while the 15-VU soak was running in the background. The soak plays the part of "other users". The overlaps were not scheduled in advance: we started the spike and the second average-load run while the first soak was still going. We analyse them on purpose here because they are a real example of the situation the assignment describes.

| Test | Alone | With the soak running (+15 VUs) | Effect |
|---|---|---|---|
| Average load (run 2), 20 VU hold: median window p95 | 159 ms (18 Nov) | 237 ms (24 Nov) | about 1.5 times slower |
| Average load (run 2): slowest 10-s window p95 | 306 ms | 838 ms | about 2.7 times slower |
| Average load (run 2): whole-run p95 / max | 168 ms / 1.12 s | 265 ms / 1.78 s | slower, still under the 1 s threshold |
| Spike (run 1), 80 VU hold: window p95 | 3.1 to 3.6 s (run 2) | 3.9 to 5.2 s (run 1) | about 1.3 times slower |
| Spike (run 1): whole-run p95 | 3.34 s | 4.50 s | threshold crossed in both |
| The soak (run 1) itself during the spike hold | median window p95 130 ms | median 4.0 s, worst window 7.8 s, max response 8.3 s | the background users suffer most |
| The soak (run 1) itself during the average-load hold | 130 ms | median 223 ms, worst window 1.74 s | slower |

What this shows:

1. **A neighbour's test makes everyone slower.** While another test ran at 80 VUs, a light 15-VU user saw p95 values of 4 to 8 seconds, compared with about 130 ms when alone. If another group runs a heavy test, our own results will look worse than the system really is.
2. **Total load is what counts, not who creates it.** 20 plus 15 VUs is 35 VUs in total, and the moderate slowdown (p95 about 240 ms) matches the stress test at 35 to 40 VUs. 80 plus 15 is 95 VUs, which fits the 4 to 5 s of the 100-VU stress test.
3. **The shop still did not fail.** Under every concurrent combination `http_req_failed` stayed at 0.00% and all checks passed, so the shop queues requests instead of rejecting them.
4. **Plan for it.** When comparing our results with other runs we check the log for overlaps first. The numbers we use to answer the questions come from the runs that were alone, and the concurrent runs are used for this comparison.

## Why results differ between runs

All groups share one server, so we recorded the time of every run. Our own overlapping tests caused the largest differences:

- **Soak run 1** overlapped spike run 1 and average-load run 2. During the overlap, 10-second window p95 values reached 7.8 s, and the maximum response time of 8.26 s comes from that period. After 23:47:30 the same test ran at about 130 ms. This is why we repeated the soak alone as run 2.
- **Spike run 1** ran on top of the soak's 15 VUs and its hold p95 was 3.9 to 5.2 s. Spike run 2, alone, had 3.1 to 3.6 s.
- **Average-load run 2** ran on top of the soak (p95 265 ms against 168 ms for the clean run on 18 Nov).

Between the two no overlapped stress runs, three hours apart, the numbers differ slightly (40-VU median p95 410 ms against 324 ms, 60-VU 1.70 s against 1.53 s). Possible causes are other groups testing at the same time, or load on the server changing with the time of day. The conclusions, roughly 40 VUs comfortable, over 1 s from about 50 VUs, are the same in both runs.