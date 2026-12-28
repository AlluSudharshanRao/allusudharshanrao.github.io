"""Writes data/blind-tests.json: all 42 X9 tests on models the simulator had never measured.

    python build_blind_tests.py <simulator working folder>
Measured watts: NVML energy counter, differenced per second. Predicted watts: the frozen "primary_D" trace.
Errors are recomputed here and must match the project's MATRIX_RESULTS.md. Baselines are B2_BY_SIZE.md / B2_RESULTS.md.
A null means the meter call stalled (review finding 4, 2026-12-25), so those seconds have no usable reading.
"""
import csv, json, re, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
SIM = Path(sys.argv[1]); X9 = SIM / "reports/x9_blind_matrix"
LIMIT = dict(a100=500, h100=700, h200=700, b200=1000)
MODELS = [("llama32_1b", "Llama 3.2 1B", 1), ("llama32_3b", "Llama 3.2 3B", 3), ("mistral_7b", "Mistral 7B", 7), ("granite31_8b", "Granite 3.1 8B", 8),
          ("gemma2_9b", "Gemma 2 9B", 9), ("mistral_nemo_12b", "Mistral Nemo 12B", 12), ("phi4", "Phi-4 14B", 14), ("phi4_fp8", "Phi-4 14B, FP8", 14),
          ("mistral_small_24b", "Mistral Small 24B", 24), ("mistral_small_24b_fp8", "Mistral Small 24B, FP8", 24), ("llama33_70b_fp8", "Llama 3.3 70B, FP8", 70)]

def table():
    out = {}
    for l in (X9 / "MATRIX_RESULTS.md").read_text(encoding="utf-8").splitlines():
        c = [x.strip() for x in l.strip("|").split("|")]
        if len(c) > 6 and c[0] in LIMIT and c[3].endswith(" A"):
            total, above, r, step = c[4].split(" / ")
            out[c[0], c[1]] = dict(total=float(total[:-1]), above=float(above[:-1]), r=float(r.split()[0]), step=float(step[:-1]), checks=c[5])
    return out

def load(job):
    gpu, model, ref = job
    cells = [p for p in (SIM / "hpc/x9_matrix_v1/results").glob(f"cell_{gpu}_*") if re.fullmatch(rf"cell_{gpu}_(ga017|gh008|gh127|gb007)_{model}_\d+", p.name)]
    assert len(cells) == 1, (gpu, model, cells)
    d = cells[0] / "graph_async"
    tr = next(r for r in csv.DictReader(open(d / "trials.csv")) if r["condition"] == "long" and int(r["trial"]) >= 0)
    b, dur, ib, ie = (float(tr[k]) for k in ("begin_s", "duration_s", "idle_begin_s", "idle_end_s"))
    t, e = [], []
    with open(d / "power_samples.csv") as f:
        rd = csv.reader(f); h = next(rd); it, ien = h.index("monotonic_s"), h.index("energy_mj")
        for row in rd:
            x = float(row[it])
            if ib - 3 < x < b + dur + 5: t.append(x); e.append(float(row[ien]) / 1e3)
    t, e = np.array(t), np.array(e)
    gaps = [(t[i] - b, t[i + 1] - b) for i in np.flatnonzero(np.diff(t) > .5)]       # stalled meter calls
    keep = np.r_[True, np.diff(e) > 0]; ct, ce = t[keep], e[keep]
    a, z = np.searchsorted(ct, ib + 1), np.searchsorted(ct, ie - .02, side="right") - 1
    idle = (ce[z] - ce[a]) / (ct[z] - ct[a])
    k = np.searchsorted(ct, b, side="right") - 1
    total = np.interp(b + dur, ct, ce) - (ce[k] + idle * (b - ct[k]))
    p = X9 / f"predictions/{gpu}/{model}/primary_D"
    s = next(r for r in csv.DictReader(open(p / "replay_summary.csv")) if r["workload"] == "long600")
    pt = float(s["idle_w"]) * max(float(s["run_end_s"]), dur) + float(s["above_idle_j"])
    err, above = 100 * (pt / total - 1), 100 * (float(s["above_idle_j"]) / (total - idle * dur) - 1)
    assert abs(err - ref["total"]) < .06 and abs(above - ref["above"]) < .06, (gpu, model, err, above, ref)
    pred = [float(r["pred_w"]) for r in csv.DictReader(open(p / "trace_graph_async_long600_1000ms.csv"))]
    n = min(int(dur), len(pred))
    m = np.diff(np.interp(b + np.arange(n + 1), ct, ce))
    m = [None if any(lo - 1 < i + 1 and i < hi + 1 for lo, hi in gaps) else round(float(v)) for i, v in enumerate(m)]
    assert max(v for v in m if v) < 1.1 * LIMIT[gpu], (gpu, model, max(v for v in m if v))
    return gpu, model, dict(gpu=gpu, model=model, total=ref["total"], above=ref["above"], r=ref["r"], passed=ref["checks"] == "PPPP", checks=ref["checks"], m=m, p=[round(v) for v in pred[:n]]), sum(v is None for v in m)

if __name__ == "__main__":
    ref = table(); assert len(ref) == 42
    with ProcessPoolExecutor(6) as ex: rows = list(ex.map(load, [(g, m, v) for (g, m), v in ref.items()]))
    for g, m, r, bad in rows:
        if bad: print("stalled", g, m, bad, "s")
    order = {m: i for i, (m, _, _) in enumerate(MODELS)}
    runs = sorted((r for _, _, r, _ in rows), key=lambda r: (order[r["model"]], list(LIMIT).index(r["gpu"])))
    print(len(runs), "runs, passed", sum(r["passed"] for r in runs), "median above idle", np.median([abs(r["above"]) for r in runs]), "median total", np.median([abs(r["total"]) for r in runs]))
    out = dict(source="NVML energy counter, NYU HPC, 2026-12-19. Traffic: Azure LLM inference trace (CC-BY 4.0), 600 s.", limit_w=LIMIT, models=[dict(id=i, name=n, size=s) for i, n, s in MODELS], runs=runs)
    dest = Path(__file__).parent.parent / "data/blind-tests.json"; dest.write_text(json.dumps(out, separators=(",", ":"))); print(dest.stat().st_size, "bytes")
