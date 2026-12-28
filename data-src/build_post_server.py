"""Numbers and charts data for the post "What an LLM server does to a GPU".

python -X utf8 data-src/build_post_server.py <graph_async folder of job 27074979>  ->  data/post-server.json
One ten-minute run: Llama 3.1 8B Instruct, vLLM 0.34, one H100 80GB, 1,434 requests from the public Azure LLM trace.
A step is "reading" if it takes in any prompt; vLLM can write for other requests in that same step.
Energy split: least squares on the energy counter, about 6,000 intervals of 0.1 s. It is an estimate, checked by halves.
"""
import csv, gzip, json, sys
import numpy as np
F = sys.argv[1]
T = {r["label"]: r for r in csv.DictReader(open(F + "/trials.csv"))}
B = float(T["long_t0"]["begin_s"]); END = 600.0
S = []
for r in csv.DictReader(gzip.open(F + "/batches.csv.gz", "rt")):
    if r["label"] != "long_t0": continue
    q = json.loads(r["reqs"]); p = [x[1] for x in q if x[1] > 1]
    S.append((float(r["gpu_start_s"]) - B, float(r["gpu_end_s"]) - B, len(q), sum(p)))
S = np.array(sorted(S)); full = S; S = S[S[:, 1] <= END]
d = S[:, 1] - S[:, 0]; read = S[:, 3] > 0
t, w, E, last = [], [], [], None
for x in csv.DictReader(gzip.open(F + "/nvml_fast.csv.gz", "rt")):
    a = int(x["t0_ns"]) / 1e9 - B
    if not -105 <= a <= 603: continue
    if x["energy_mj"] and (not E or int(x["energy_mj"]) != E[-1][1]): E.append((a, int(x["energy_mj"])))
    if x["instant_gpu_mw"] and x["instant_gpu_mw"] != last: last = x["instant_gpu_mw"]; t.append(a); w.append(int(last) / 1000)
t, w, E = np.array(t), np.array(w), np.array(E, float); E[:, 1] /= 1000
counter = lambda a: np.interp(a, E[:, 0], E[:, 1])
total = counter(END) - counter(0)

# Watts while writing with n answers at once: readings whose previous 0.15 s held only such steps.
watts = {}
for a, p in zip(t, w):
    if not .2 < a < END: continue
    i, j = np.searchsorted(S[:, 1], a - .15), np.searchsorted(S[:, 0], a); k = S[i:j]
    if len(k) and not k[:, 3].any() and len(set(k[:, 2])) == 1 and (k[:, 1] - k[:, 0]).sum() > .135: watts.setdefault(int(k[0, 2]), []).append(p)
batch = []
for n in range(1, 11):
    m = ~read & (S[:, 2] == n); ms, wt = np.median(d[m]) * 1e3, np.median(watts[n])
    batch.append(dict(n=n, ms=round(ms, 2), w=round(wt), j=round(ms / 1e3 * wt / n, 3), steps=int(m.sum()), readings=len(watts[n])))

# Energy split.
e = E[(E[:, 0] > 0) & (E[:, 0] < END)]; edges = e[:, 0]
def seconds(mask, weight=None):
    v = d[mask] * (1 if weight is None else weight[mask]); cs = np.concatenate([[0], np.cumsum(v)])
    a, b = S[mask, 0], S[mask, 1]
    pts = np.stack([a, b], 1).ravel(); val = np.stack([cs[:-1], cs[1:]], 1).ravel()
    return np.diff(np.interp(edges, pts, val))
rd, wr, wn = seconds(read), seconds(~read), seconds(~read, S[:, 2]); idle = np.diff(edges) - rd - wr
A = np.stack([idle, rd, wr, wn], 1); y = np.diff(e[:, 1]); half = len(y) // 2
def split(rows): 
    c = np.linalg.lstsq(A[rows], y[rows], rcond=None)[0]; part = A.sum(0) * c
    return c, np.array([part[1], part[2] + part[3], part[0]]) / part.sum() * 100
c, share = split(slice(None)); c1, h1 = split(slice(0, half)); c2, h2 = split(slice(half, None))
print('halves fitted separately', c1.round(2), c2.round(2), 'read seconds in each', rd[:half].sum().round(1), rd[half:].sum().round(1))
boot = np.random.default_rng(0); bs = np.array([split(boot.integers(0, len(y), len(y)))[1] for _ in range(300)]); print('95% range', np.percentile(bs, [2.5, 97.5], axis=0).round(2))
print("watts idle/read/write+perN", c.round(1), "share read,write,idle", share.round(1), "halves", h1.round(1), h2.round(1), "R2", round(1 - ((y - A @ c) ** 2).sum() / ((y - y.mean()) ** 2).sum(), 3))
tin, tout = S[:, 3].sum(), S[:, 2].sum()
req = [r for r in csv.DictReader(open(F + "/requests.csv")) if r["label"].startswith("long")]
assert len(req) == 1434 and sum(int(r["prompt"]) for r in req) == full[:, 3].sum() and sum(int(r["tokens_out"]) for r in req) == full[:, 2].sum()
tl = [float(d[read].sum()), float(d[~read].sum())]; tl.append(END - sum(tl))
out = dict(source="H100, job 27074979; NVML energy counter and instant power; Azure LLM inference trace 2023 (CC-BY 4.0)",
    tokens=[int(tin), int(tout)], seconds=[round(v, 1) for v in tl], energy_pct=[round(v, 1) for v in share], total_j=round(total), mean_w=round(total / END),
    batch=batch, reads=[[int(p), round(v * 1e3, 1)] for p, v in zip(S[read, 3], d[read])],
    idle=dict(before=0, loaded=round(float(T["long_t0"]["idle_counter_power_w"]))),
    light=[dict(seconds=round(float(r["duration_s"]), 1), n=int(r["n_requests"]), w=round(float(r["counter_power_w"]), 1), idle_w=round(float(r["idle_counter_power_w"]), 1)) for k, r in T.items() if k.startswith("light_t")],
    window=dict(a=10, b=21, reads=[[round(a, 3), round(b, 3), int(k)] for a, b, _, k in S if k and b > 10 and a < 21]),
    peak_w=round(w[(t > 0) & (t < END)].max()), over_700=round(float((w[(t > 0) & (t < END)] > 700).mean() * 100), 1))
W = [r for r in csv.DictReader(open(F + "/power_samples.csv")) if r["label"].startswith("idle_pre")]; out["idle"]["before"] = round(float(np.median([float(r["power_w"]) for r in W])))
out = json.loads(json.dumps(out, default=float))
json.dump(out, open("data/post-server.json", "w"), separators=(",", ":"))
print({k: v for k, v in out.items() if k != "reads"})
r = np.array(out["reads"]); print("longest pause", r[r[:, 1].argmax()], "4000+", np.median(r[r[:, 0] >= 4000, 1]), "3 longest", sorted(r[:, 1])[-3:], "avg at once", (d * S[:, 2]).sum() / d.sum(), "prompts per reading step >1:", 0)
print("J per token read", share[0] / 100 * total / tin, "J per token written", share[1] / 100 * total / tout)
