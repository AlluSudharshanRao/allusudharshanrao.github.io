"""Live trace for the landing page: instant GPU power, every new NVML reading (about 10 per second).

python build_live_trace.py <graph_async folder> <output.js> [preview.png]
Same H100 run as the requests (job 27074979). Row in `power`: seconds from start, watts.
`asks`: when each request was first read by the model, its length, and how long the answer took.
"""
import bisect, csv, gzip, json, sys
folder, out = sys.argv[1], sys.argv[2]
begin = next(float(r["begin_s"]) for r in csv.DictReader(open(folder + "/trials.csv")) if r["condition"] == "long")
power, last = [], None
with gzip.open(folder + "/nvml_fast.csv.gz", "rt") as f:
    r = csv.reader(f); h = next(r); iw, it = h.index("instant_gpu_mw"), h.index("instant_gpu_ts_us")
    for x in r:
        if x[iw] and x[iw] != last:
            last = x[iw]; s = int(x[0]) / 1e9 - begin
            if 0 <= s <= 600: power.append([round(s, 2), round(int(last) / 1000)])
asks = sorted([round(float(r["arrival_s"]), 2), int(r["prompt"]), int(r["tokens_out"]), round(float(r["finished_s"]) - float(r["arrival_s"]), 1)]
              for r in csv.DictReader(open(folder + "/requests.csv")) if r["label"].startswith("long"))
json.dump(dict(power=power, asks=asks), open(out, "w"), separators=(",", ":"))
s = open(out).read(); open(out, "w").write("window.LIVE=" + s + ";\n")
w = [p[1] for p in power]; print(len(power), "readings", min(w), max(w), "asks", len(asks))
# Does a new question cause a spike? Highest reading within 0.25 s after a long question, against all readings.
t = [p[0] for p in power]
def peak(a): return max((w[i] for i in range(bisect.bisect_left(t, a), bisect.bisect_right(t, a + .25))), default=0)
big = [peak(a[0]) for a in asks if a[1] > 1500]
print("share of readings over 550 W: %.2f; after a question over 1,500 tokens: %.2f" % (sum(x > 550 for x in w) / len(w), sum(x > 550 for x in big) / len(big)))
if len(sys.argv) > 3:
    import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
    fig, ax = plt.subplots(3, 1, figsize=(16, 9))
    for a, s0 in zip(ax, (85, 200, 400)):
        a.plot(t, w, lw=1.3); a.set_xlim(s0, s0 + 16); a.set_ylim(0, 800)
        a.scatter([q[0] for q in asks], [40] * len(asks), s=[q[1] / 30 for q in asks], c="r")
    plt.savefig(sys.argv[3], dpi=60)
