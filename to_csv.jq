# The rows of one run for `results/`, from the JSON that `measure.yml` makes:
#
#     jq -r -f to_csv.jq run.json
#
# The columns are in the README. A benchmark that only one of the two commits has
# is empty for the other. Nothing has a comma in it, so nothing is in quotes.

def ms: if . then .nanoseconds / 1e6 * 1000 | round / 1000 else null end;
def mwords: if . then .allocated_words / 1e6 * 10000 | round / 10000 else null end;
def by_name: map({ key: .name, value: . }) | from_entries;

(.base | by_name) as $base
| (.head | by_name) as $head
| ([.head[].name] + [.base[].name | select($head[.] == null)])[] as $name
| [ .date, .commit[:12], .base_commit[:12], $name,
    ($base[$name] | ms), ($head[$name] | ms),
    ($base[$name] | mwords), ($head[$name] | mwords),
    .benchmarks_changed, (.cpu | gsub(","; "")) ]
| join(",")
