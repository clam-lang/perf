# How fast the Clam compiler is

The `main` of [Clam](https://github.com/clam-lang/clam) is measured after each push, with the benchmarks in its [`bench/`](https://github.com/clam-lang/clam/tree/main/bench). `results/` has a directory for each month, with a CSV file for each day, as `results/2026-12/2026-12-30.csv`. The day is that of the run, in UTC. [measure.yml](.github/workflows/measure.yml) adds to it.

There is a row for each benchmark of each run:

| Column | What it is |
| --- | --- |
| `date`, `commit` | the commit that was measured, and when it was committed |
| `base_commit` | the commit of the run before, which is measured again in the same job. If that was not possible, it is `commit` itself. |
| `benchmark` | the name of the benchmark |
| `base_ms`, `ms` | how long one compilation takes, with the base and with the commit |
| `base_mwords`, `mwords` | how many million words one compilation allocates |
| `benchmarks_changed` | whether `bench/` differs between the two, so that they may not measure the same |
| `cpu` | the processor of the runner |

- **Times of two runs can not be compared**, as the runners are not all equally fast. Compare `ms` with `base_ms` in one row.
- Allocations can, as long as `bench/` did not change in between.
- If several pushes came while one was measured, one run spans them all.

## Queries

With [DuckDB](https://duckdb.org), in a clone of this repository. What changed most in one run:

```
duckdb -c "
  set timezone = 'UTC';
  select date, commit, benchmark,
         round(100 * (mwords / base_mwords - 1), 1) as allocated_percent,
         round(100 * (ms / base_ms - 1), 1) as time_percent
  from 'results/*/*.csv'
  order by abs(mwords / base_mwords - 1) desc
  limit 10"
```

How one benchmark went over time. `time_index` starts near 100 and follows the change in each run, so that it does not depend on the runner:

```
duckdb -c "
  set timezone = 'UTC';
  select date, commit, mwords,
         round(100 * exp(sum(ln(ms / base_ms)) over (order by date)), 1) as time_index
  from 'results/*/*.csv'
  where benchmark = 'stages/compile'
  order by date"
```
