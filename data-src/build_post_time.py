"""Builds data/post-time.json for "Reading GPU power in time and frequency".

  python -X utf8 data-src/build_post_time.py <graph_async folder> <recon h100 folder>

First folder: the ten-minute H100 run (job 27074979). Second: the square-wave test on another H100 (job 26459285).
The GPU meter gives a new value every 100 ms, as a short snapshot ("instant") and as an average of the last second.
"""
import csv, gzip, json, sys
from pathlib import Path
import numpy as np

SERVE, RECON = Path(sys.argv[1]), Path(sys.argv[2])
B = 612484.20877365  # start of the ten minutes, same clock as post-server.json

def changes(path, keys, t0=0):
    out, last = {k: [] for k in keys}, dict.fromkeys(keys)
    for x in csv.DictReader(gzip.open(path, "rt")):
        for k in keys:
            if x[k] and x[k] != last[k]: last[k] = x[k]; out[k].append((int(x["t0_ns"]) / 1e9 - t0, int(x[k]) / 1000))
    return {k: np.array(v) for k, v in out.items()}

def spectrum(t, w, a, b, n, fs=10):
    """Average windowed spectrum (Welch): share of all the swing at each frequency."""
    y = np.interp(np.arange(a, b, 1 / fs), t, w); h = np.hanning(n)
    s = np.mean([np.abs(np.fft.rfft((y[i:i + n] - y[i:i + n].mean()) * h)) ** 2 for i in range(0, len(y) - n + 1, n // 2)], 0)
    return np.fft.rfftfreq(n, 1 / fs), s

d = changes(SERVE / "nvml_fast.csv.gz", ["instant_gpu_mw", "average_gpu_mw", "energy_mj"], B)
I, A, E = (d[k][(d[k][:, 0] > -2) & (d[k][:, 0] < 602)] for k in ("instant_gpu_mw", "average_gpu_mw", "energy_mj"))
run = lambda x: x[(x[:, 0] > 0) & (x[:, 0] < 600)]
en = lambda t: np.interp(t, E[:, 0], E[:, 1])
peak = {}
for w in (1, 5, 10, 30, 60):
    g = np.arange(0, 600 - w, .1); p = (en(g + w) - en(g)) / w; peak[w] = [round(p.min()), round(p.max())]
f, si = spectrum(*I.T, 1, 599, 600); _, sa = spectrum(*A.T, 1, 599, 600)
keep = [[lo, hi, round(float(np.sqrt(sa[k].sum() / si[k].sum())), 4)] for lo, hi in ((.1, .3), (.3, 1), (1, 2), (2, 5)) for k in [(f >= lo) & (f < hi)]]
c = run(I)[run(I)[:, 1].argmax(), 0]
cut = lambda x, a, b: [[round(t - a, 2), round(w)] for t, w in x if a <= t <= b]

q = changes(RECON / "square_noenergy_samples.csv.gz", ["instant_gpu_mw"])["instant_gpu_mw"]
seg = [r for r in csv.DictReader(open(RECON / "square_segments.csv")) if r["sampling_pass"] == "noenergy" and r["label"] == "square_2000"][0]
a, b = int(seg["begin_ns"]) / 1e9, int(seg["end_ns"]) / 1e9; n = 172  # eight on-off cycles
fq, sq = spectrum(*q.T, a, a + 17.2, n); fi, s16 = spectrum(*I.T, 1, 599, n)
share = lambda s: [round(float(v), 4) for v in s[1:] / s[1:].sum()]
out = dict(source="H100 jobs 27074979 (serving, ten minutes) and 26459285 (square wave, 2 s period)", peak=round(run(I)[:, 1].max()), peak_avg=round(run(A)[:, 1].max()),
  over=[round(float((run(x)[:, 1] > 700).mean() * 100), 1) for x in (I, A)], mean=[round(run(x)[:, 1].mean()) for x in (I, A)], windows=peak, kept=keep,
  close=dict(at=round(float(c), 1), instant=cut(I, c - 10, c + 10), average=cut(A, c - 10, c + 10)),
  square=dict(seconds=round(b - a, 1), cycle=round((b - a) / 8, 2), near=round(float(sq[7:10].sum() / sq[1:].sum() * 100)), trace=cut(q, a, a + 17.2), hz=[round(float(v), 4) for v in fq[1:]], share=share(sq)), serve16=dict(near=round(float(s16[7:10].sum() / s16[1:].sum() * 100)), top=round(float(s16[1:].max() / s16[1:].sum() * 100)), share=share(s16)))
Path("data/post-time.json").write_text(json.dumps(out)); o = {k: v for k, v in out.items() if k not in ("close", "square", "serve16")}
print(o); print("square peaks", [(out["square"]["hz"][i], out["square"]["share"][i]) for i in np.argsort(out["square"]["share"])[::-1][:12]])
print("serve peaks", [(out["square"]["hz"][i], out["serve16"]["share"][i]) for i in np.argsort(out["serve16"]["share"])[::-1][:12]])
w = np.array(out["square"]["trace"]); print(out["square"]["cycle"], out["square"]["near"], out["serve16"]["near"], out["serve16"]["top"]); print("square levels", np.percentile(w[:, 1], [5, 25, 50, 75, 95]), "close around", c)
