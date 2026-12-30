# How fast the Clam compiler is

`history.jsonl` has a line of JSON for each time that the `main` of [Clam](https://github.com/clam-lang/clam) was measured, the oldest first. [measure.yml](.github/workflows/measure.yml) adds them. The benchmarks are in Clam's own [`bench/`](https://github.com/clam-lang/clam/tree/main/bench).

| Field | What it is |
| --- | --- |
| `commit`, `date` | the commit of Clam that was measured, and when it was committed |
| `head` | what was measured of it: `nanoseconds` and `allocated_words` of one compilation, for each benchmark |
| `base_commit`, `base` | the `commit` of the line before, measured again in the same job. If that was not possible, it is `commit` itself. |
| `benchmarks_changed` | whether `bench/` differs between the two, so that they may not measure the same |
| `cpu` | the processor of the runner |

`allocated_words` can be compared between any two lines, as long as `bench/` did not change between them. `nanoseconds` can not, as the runners are not all equally fast: compare `head` with `base` of one line.

If several pushes came while one was measured, one line spans them all.

This prints how much one benchmark changed in each line, in percent of time:

```
git pull
jq -r --arg name stages/compile '
  def time(runs): runs[] | select(.name == $name) | .nanoseconds;
  [.date, .commit[:8], (100 * (time(.head) / time(.base) - 1) | round)] | @tsv' history.jsonl
```
