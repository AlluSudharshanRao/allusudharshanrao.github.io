"""Builds data/post-verifier.json from the JobDx benchmark reports: python -X utf8 data-src/build_post_verifier.py <jobdx folder>"""
import json, sys
from pathlib import Path
R = Path(sys.argv[1]) / "reports"
RUNS = {"own": ("20261220-170051-vllm-b455c7", "20261220-174800-vllm-no-verifier-810c4f"), "outside": ("20261220-170012-gpualert3-vllm-b455c7", "20261220-171445-gpualert3-vllm-no-verifier-810c4f")}
out = {}
for k, runs in RUNS.items():
    for name, run in zip(("with", "without"), runs):
        r = json.loads((R / f"{run}.json").read_text(encoding="utf-8"))["results"]; ok = [x for x in r if x["status"] == "AWAITING_APPROVAL"]; good = sum(x["correct_top1"] for x in ok)
        out[f"{k}_{name}"] = dict(run=run, n=len(r), right=good, wrong=len(ok) - good, person=len(r) - len(ok), no_known_cause=sum(x["expected"] == "unknown" for x in r))
Path("data/post-verifier.json").write_text(json.dumps(out, indent=1)); print(out)
