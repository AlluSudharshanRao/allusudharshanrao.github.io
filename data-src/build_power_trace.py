"""Build data/power-trace.json from the simulator project's raw recordings.

Run from the simulator project folder:
    python build_power_trace.py <output.json>
Measured power is the NVML energy counter, differenced per second. Predicted power is the simulator's
frozen 1-second trace. Reported errors are copied from the project's own score files.
"""
import csv, json, sys
from bisect import bisect_left

R8 = "hpc/vllm_r8_v1/results/llama31_8b_job_26169229/graph_async"
X6 = "hpc/xgpu_pilot_v3/results/test_{}/graph_async"
P6 = "reports/x6_gpu_description/predictions/{}/test_{}/d4_D/trace_graph_async_long600_1000ms.csv"
RUNS = [
    dict(id="a100", gpu="A100", node="ga032", job="26169229", dir=R8, energy_err=-3.0, r=0.957,
         pred="reports/r9_kernel_model/predictions/calibrated_llama31_8b_job_26169229/trace_graph_async_long_1000ms.csv",
         note="Forty-minute run. The energy fit used this card; a second A100 was off by 3.4%."),
    dict(id="h100", gpu="H100", node="gh005", job="27074979", dir=X6.format("h100_gh005_27074979"),
         pred=P6.format("h100", "h100_gh005_27074979"), energy_err=-2.3, r=0.992, note="Ten-minute run, predicted blind."),
    dict(id="h200", gpu="H200", node="gh123", job="27074981", dir=X6.format("h200_gh123_27074981"),
         pred=P6.format("h200", "h200_gh123_27074981"), energy_err=-3.1, r=0.994, note="Ten-minute run, predicted blind."),
    dict(id="b200", gpu="B200", node="gb008", job="27074983", dir=X6.format("b200_gb008_27074983"),
         pred=P6.format("b200", "b200_gb008_27074983"), energy_err=2.0, r=0.994, note="Ten-minute run, predicted blind."),
]

def measured(folder):
    trial = next(r for r in csv.DictReader(open(folder + "/trials.csv")) if r["condition"] == "long")
    begin, end = float(trial["begin_s"]), float(trial["end_s"])
    t, e, last = [], [], None
    for r in csv.DictReader(open(folder + "/power_samples.csv")):
        x = float(r["energy_mj"])
        if x != last:
            t.append(float(r["monotonic_s"])); e.append(x / 1e3); last = x
    def at(s):
        i = min(max(bisect_left(t, s), 1), len(t) - 1)
        return e[i-1] + (e[i] - e[i-1]) * (s - t[i-1]) / (t[i] - t[i-1])
    return [at(begin + k + 1) - at(begin + k) for k in range(int(end - begin))]

out = []
for run in RUNS:
    m = measured(run.pop("dir"))
    p = [float(r["pred_w"]) for r in csv.DictReader(open(run.pop("pred")))]
    n = min(len(m), len(p))
    m, p = [round(v) for v in m[:n]], [round(v) for v in p[:n]]
    assert abs((sum(p) / sum(m) - 1) * 100 - run["energy_err"]) < 0.1, run["id"]
    out.append(run | dict(seconds=n, measured_w=m, predicted_w=p))
json.dump(dict(model="Llama-3.1-8B-Instruct", engine="vLLM 0.34", step_s=1,
               source="NVML energy counter on NYU HPC; Azure LLM inference trace 2023 (CC-BY 4.0)", runs=out),
          open(sys.argv[1], "w"), separators=(",", ":"))
for r in out: print(r["gpu"], r["seconds"], min(r["measured_w"]), max(r["measured_w"]), "ok")
