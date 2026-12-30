# Benchmarks of `main`

`history.jsonl` has a line of JSON for each time that `main` was measured, the oldest first. [benchmarks.yml](https://github.com/clam-lang/clam/blob/main/.github/workflows/benchmarks.yml) adds them. Do not merge this branch.

| Field | What it is |
| --- | --- |
| `commit`, `date` | the commit of `main` that was measured, and when it was committed |
| `head` | what was measured of it: `nanoseconds` and `allocated_words` of one compilation, for each benchmark |
| `base_commit`, `base` | the `commit` of the line before, measured again in the same job. If that was not possible, it is `commit` itself. |
| `benchmarks_changed` | whether `bench/` differs between the two, so that they may not measure the same |
| `cpu` | the processor of the runner |

`allocated_words` can be compared between any two lines. `nanoseconds` can not, as the runners are not all equally fast: compare `head` with `base` of one line.

If several pushes came while one was measured, one line spans them all.

This prints how much one benchmark changed in each line, in percent of time:

```
git fetch origin benchmarks
git show origin/benchmarks:history.jsonl | jq -r --arg name stages/compile '
  def time(runs): runs[] | select(.name == $name) | .nanoseconds;
  [.date, .commit[:8], (100 * (time(.head) / time(.base) - 1) | round)] | @tsv'
```
