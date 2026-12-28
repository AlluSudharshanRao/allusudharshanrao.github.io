"""Build the request stream: one row per real request in the 10-minute H100 run (job 27074979).

python build_requests.py <graph_async folder> <output.js>
Row: start of answer (s), seconds spent writing, prompt tokens, answer tokens.
"""
import csv, json, sys
rows = []
for r in csv.DictReader(open(sys.argv[1] + "/requests.csv")):
    if r["label"].startswith("long"):
        a, b = float(r["first_token_s"]), float(r["finished_s"])
        rows.append([round(a, 2), round(b - a, 2), int(r["prompt"]), int(r["tokens_out"])])
rows.sort()
assert len(rows) == 1434
open(sys.argv[2], "w").write("window.REQUESTS=" + json.dumps(rows, separators=(",", ":")) + ";\n")
q = lambda v, p: sorted(v)[int(p * (len(v) - 1))]
for name, v in (("start", [r[0] for r in rows]), ("secs", [r[1] for r in rows]), ("prompt", [r[2] for r in rows]), ("out", [r[3] for r in rows])):
    print(name, [q(v, p) for p in (0, .1, .5, .9, .99, 1)])
c = [sum(r[0] <= t < r[0] + r[1] for r in rows) for t in range(0, 600)]
print("at once", [q(c, p) for p in (0, .1, .5, .9, 1)])
