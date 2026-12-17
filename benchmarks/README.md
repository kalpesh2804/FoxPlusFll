# FoxPlus Performance Benchmark: 2 GB, 3.9 GB and 10 GB tables

**FoxPlus 0.2.4.0 (Beta) · measured on 17 December 2026**

This report compares how long common Visual FoxPro operations take on tables of 2 GB, 3.9 GB and 10 GB. Every number below was measured on the machine described in [Test machine](#test-machine). The scripts and the raw timings of every run are in this folder, so you can check them or run the benchmark yourself.

## What was compared

| Size | Rows | How the table is opened |
|---|--:|---|
| 2 GB | 2,147,483 | Native VFP with FoxPlus large-table support (`SYS(5002)`/`SYS(5005)` on), **and** DBFX |
| 3.9 GB | 4,089,446 | Native VFP with FoxPlus large-table support, **and** DBFX |
| 10 GB | 10,737,418 | DBFX only |

- **Why 3.9 GB and not 4 GB.** A native VFP table cannot reach 4 GB (4,294,967,295 bytes). 3,900 MB is the largest size the benchmark uses natively.
- **Why 10 GB is DBFX only.** Native VFP cannot open a table over 4 GB at all, so there is no native number to compare with.
- **Why DBFX is also measured at 2 GB and 3.9 GB.** It shows what DBFX costs against native VFP on the same table.

Each row is 1,000 bytes: `id I, grp I, amt N(12,2), dt D, code C(20), payload C(250), pad1 C(250), pad2 C(250), pad3 C(201)`. The same FoxPro code ran in both modes; DBFX mode used automatic routing (`SYS(5088, 2)`), so the commands were not rewritten by hand.

## How it was measured

- Each configuration ran **3 times**. The tables show the **median** of the 3 runs; [Spread between runs](#spread-between-runs) shows the fastest and slowest.
- Times are `SECONDS()` differences inside VFP, in seconds.
- Each run started a fresh VFP 9 process, created its table from scratch, then ran the 13 operations in the order shown.
- **The files were in the Windows file cache.** The machine has 64 GB of RAM, more than the largest table, and the tables were written just before they were read. The results show CPU and engine speed, not disk speed. On a machine with less RAM than the table, or on a network share, full-table operations will be slower.
- No other test was started during the runs. One other VFP process was open and idle when checked before the runs; other background activity on the PC was not controlled.

## Results (seconds, median of 3 runs)

| Operation | Native 2 GB | Native 3.9 GB | DBFX 2 GB | DBFX 3.9 GB | **DBFX 10 GB** |
|---|--:|--:|--:|--:|--:|
| Create table and fill it (`APPEND FROM`, 50,000 rows at a time) | 3.53 | 7.08 | 5.30 | 10.3 | 28.1 |
| `REPLACE ALL` of 2 fields | 2.29 | 6.77 | 2.11 | 4.94 | 19.0 |
| `COUNT FOR` (no index) | 0.74 | 2.05 | 0.69 | 1.32 | 5.31 |
| `SUM` of a numeric field | 0.70 | 1.34 | 0.58 | 1.13 | 4.58 |
| `SCAN … ENDSCAN` loop in FoxPro code, every row | 0.88 | 1.74 | 26.3 | 49.6 | 129.0 |
| `INDEX ON` an integer field | 1.03 | 2.20 | 0.81 | 1.76 | 7.58 |
| 2,000 `SEEK`s spread over the table | 0.10 | 0.12 | 0.07 | 0.07 | 0.18 |
| 2,000 `GO` to scattered records | 0.12 | 0.13 | 0.07 | 0.06 | 0.16 |
| `LOCATE FOR` near the last record (see note 3) | 0.000 | 0.001 | 0.70 | 1.41 | 4.62 |
| SQL `SELECT … WHERE grp = 42 GROUP BY` | 0.60 | 1.21 | 0.65 | 1.26 | 4.43 |
| SQL `SELECT … GROUP BY` over all rows | 1.24 | 2.46 | 1.52 | 2.94 | 7.08 |
| `REPLACE NEXT 10000` in the middle | 0.009 | 0.009 | 0.28 | 0.23 | 0.26 |
| 1,000 × `APPEND BLANK` + `REPLACE` | 0.008 | 0.008 | 0.08 | 0.08 | 0.07 |

### DBFX compared with native VFP on the same table

Below 1.0× DBFX was faster; above 1.0× it was slower.

| Operation | DBFX ÷ native at 2 GB | DBFX ÷ native at 3.9 GB |
|---|--:|--:|
| Create table and fill it (`APPEND FROM`, 50,000 rows at a time) | 1.50× | 1.45× |
| `REPLACE ALL` of 2 fields | 0.92× | 0.73× |
| `COUNT FOR` (no index) | 0.94× | 0.64× |
| `SUM` of a numeric field | 0.83× | 0.84× |
| `SCAN … ENDSCAN` loop in FoxPro code, every row | 30.02× | 28.50× |
| `INDEX ON` an integer field | 0.79× | 0.80× |
| 2,000 `SEEK`s spread over the table | 0.72× | 0.62× |
| 2,000 `GO` to scattered records | 0.53× | 0.50× |
| SQL `SELECT … WHERE grp = 42 GROUP BY` | 1.08× | 1.04× |
| SQL `SELECT … GROUP BY` over all rows | 1.23× | 1.19× |
| `REPLACE NEXT 10000` in the middle | 30.78× | 25.67× |
| 1,000 × `APPEND BLANK` + `REPLACE` | 10.50× | 10.25× |

## Correctness checks

The value each operation produced. Native and DBFX agree in every column.

| Check | Native 2 GB | DBFX 2 GB | Native 3.9 GB | DBFX 3.9 GB | DBFX 10 GB |
|---|--:|--:|--:|--:|--:|
| Rows after create | 2147483 2048 MB | 2147483 2048 MB | 4089446 3900 MB | 4089446 3900 MB | 10737418 10240 MB |
| `COUNT FOR grp = 42` | 21475 | 21475 | 40895 | 40895 | 107374 |
| `SUM amt` | 1073080256.75 | 1073080256.75 | 2043577542.50 | 2043577542.5 | 5365903425.5 |
| Rows visited by `SCAN` | 2147483 | 2147483 | 4089446 | 4089446 | 10737418 |
| `SEEK`s that found the right row | 2000 | 2000 | 2000 | 2000 | 2000 |
| `GO`s that landed on the right row | 2000 | 2000 | 2000 | 2000 | 2000 |
| Record found by `LOCATE` | 2147478 | 2147478 | 4089441 | 4089441 | 10737413 |
| Rows counted by the SQL `WHERE` | 21475 | 21475 | 40895 | 40895 | 107374 |
| Groups returned | 100 | 100 | 100 | 100 | 100 |
| Rows after appending | 2148483 | 2148483 | 4090446 | 4090446 | 10738418 |

## What the numbers show

1. **Set-based commands run at about native speed on DBFX.** `COUNT`, `SUM`, `REPLACE ALL`, `INDEX ON` and SQL `SELECT` took between 0.6× and 1.25× the native time on the same table.
2. **They grow somewhat faster than the table.** From 3.9 GB to 10 GB (2.6× the rows) these commands took 2.4× to 4.3× longer: for example `SUM` 1.13 s → 4.58 s and `INDEX ON` 1.76 s → 7.58 s.
3. **`SEEK` and `GO` stay fast at any size.** 2,000 seeks took 0.18 s on the 10 GB table, about 0.09 ms each.
4. **FoxPro code that walks every row is about 30× slower on DBFX.** A `SCAN … ENDSCAN` loop over all rows took 26 s at 2 GB on DBFX against 0.9 s natively, and 129 s on the 10 GB table. Where you can, use `COUNT`, `SUM`, `CALCULATE`, `REPLACE … FOR` or SQL instead of a `SCAN` loop on a DBFX table.
5. **Single-row writes cost more on DBFX, but stay small.** `REPLACE NEXT 10000` took 0.23–0.28 s and 1,000 `APPEND BLANK`s 0.07–0.08 s, against under 0.01 s natively.
6. **Creating and filling a table** with `APPEND FROM` was 1.5× slower on DBFX: 28 s for the 10 GB table.

## Notes

1. **Correctness.** Every operation produced the same result natively and on DBFX, in all 3 runs: see [Correctness checks](#correctness-checks). The only difference is in how one number is displayed: at 3.9 GB, `TRANSFORM()` of the `SUM` result shows `2043577542.5` on DBFX and `2043577542.50` natively. The value is the same.
2. **Runs varied.** Run 3 was clearly slower than runs 1 and 2 for DBFX 2 GB and for both 3.9 GB configurations (total 62 s against 36–39 s for DBFX 2 GB, and 52 s against 22 s for native 3.9 GB); the 10 GB runs were within 6% of each other. The slowest single time was 7.5× its median (`REPLACE ALL`, DBFX 2 GB). This is why the tables use the median; [Spread between runs](#spread-between-runs) shows every range.
3. **`LOCATE` is not a like-for-like comparison.** The table had an index tag on `id`, and VFP's Rushmore used it for `LOCATE FOR id = n` even with no index order set, so the native time is close to 0. DBFX does not use indexes for `LOCATE`; it read the table up to the last records.
4. **One DBFX bug was found while writing this benchmark.** In FoxPlus 0.2.4.0, `RECCOUNT()` used inside a `FOR` condition on a DBFX table (`COUNT FOR`, `LOCATE FOR`, `SCAN FOR`) returns 64 instead of the record count, so those commands select the wrong rows. The benchmark uses a variable instead (`n = RECCOUNT() - 5`, then `LOCATE FOR id = m.n`). The fix will be in the next release.

## Test machine

| | |
|---|---|
| CPU | Intel Core Ultra 9 285K (24 cores) |
| RAM | 64 GB |
| Disk | GIGABYTE GP-AG41TB NVMe SSD, NTFS (table files) |
| Operating system | Windows 11 Pro 10.0.26300 |
| Visual FoxPro | VFP 9 SP2 (9.0.00.7423) |
| FoxPlus | 0.2.4.0, the signed build published in the v0.2.4-beta release |
| VFP buffer memory | `SYS(3050, 1, 128 MB)`, `SYS(3050, 2, 64 MB)` |

## Spread between runs

Fastest–slowest of the 3 runs, in seconds.

| Operation | Native 2 GB | Native 3.9 GB | DBFX 2 GB | DBFX 3.9 GB | DBFX 10 GB |
|---|--:|--:|--:|--:|--:|
| create_append_from | 3.36–3.97 | 6.43–8.01 | 5.28–10.9 | 8.91–10.6 | 23.8–34.1 |
| replace_all_2_fields | 2.03–4.71 | 3.74–14.4 | 1.95–15.8 | 4.13–7.69 | 18.5–21.9 |
| count_for_noindex | 0.49–1.29 | 1.10–4.29 | 0.67–0.86 | 1.08–2.26 | 4.65–6.62 |
| sum_all | 0.55–1.53 | 1.16–3.90 | 0.55–0.66 | 0.91–1.56 | 4.56–4.80 |
| scan_loop | 0.75–0.97 | 1.44–5.79 | 24.0–28.9 | 41.3–51.0 | 126.4–129.7 |
| index_on_int | 1.01–1.66 | 1.82–5.69 | 0.78–1.21 | 1.39–7.75 | 7.35–8.55 |
| seek_2000 | 0.10–0.14 | 0.09–0.39 | 0.05–0.08 | 0.05–0.11 | 0.13–0.21 |
| go_random_2000 | 0.11–0.16 | 0.09–0.39 | 0.05–0.08 | 0.05–0.07 | 0.12–0.24 |
| locate_noindex | 0.000–0.001 | 0.000–0.001 | 0.64–0.79 | 1.04–2.01 | 4.13–5.01 |
| sql_where_group | 0.57–0.83 | 0.98–3.72 | 0.58–0.70 | 0.97–1.61 | 4.43–4.50 |
| sql_group_all | 1.11–2.43 | 1.95–5.29 | 1.47–1.78 | 2.49–3.92 | 6.77–7.28 |
| replace_next_10000 | 0.008–0.01 | 0.009–0.01 | 0.23–0.29 | 0.18–0.28 | 0.26–0.28 |
| append_blank_1000 | 0.007–0.009 | 0.007–0.01 | 0.06–0.09 | 0.05–0.08 | 0.05–0.09 |

## Files in this folder

| File | Contents |
|---|---|
| `raw_results.csv` | Every timing and check value of all 15 runs |
| `scripts/bench.prg` | Starts one run: loads FoxPlus, sets native or DBFX mode, compiles and runs `ops.prg` |
| `scripts/ops.prg` | The 13 timed operations |
| `scripts/runall.sh` | Runs the 5 configurations 3 times |

The scripts are exactly as they ran. They use the test machine's folders (`D:\FoxPlusTest\…`); change those paths before running them. Each run needs about 2.5× the table size in free disk space.

To run one configuration from VFP 9:

```foxpro
DO bench WITH "N", 2048, "2048N_r1"     && native, 2 GB
DO bench WITH "X", 10240, "10240X_r1"   && DBFX, 10 GB
```
