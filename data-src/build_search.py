"""Writes data/search.json from the search project's own files.

speed: docs/figures/search-v1/summary.csv (one CPU node, 4 threads, top 1,000, 2,000 validation queries, pretrained e5-small-v2).
training, final: artifacts/torch-final-20261220/artifacts/final/report.md (2026-12-20).
"""
import csv, json, re
from pathlib import Path
repo = Path.home() / "OneDrive/Desktop/Learning-to-Rank_Retrieval_Optimization_System"
final = repo / "artifacts/torch-final-20261220/artifacts"
rows = {r["configuration"]: r for r in csv.DictReader(open(repo / "docs/figures/search-v1/summary.csv"))}
speed = [dict(id=k, qps=round(float(r["median_batch_qps"]), 1), p95_ms=round(float(r["search_p95_ms"]), 1), recall=float(r["judged_recall_at_1000"]), mrr=round(float(r["mrr_at_10"]), 3))
         for k in ("hnsw-ef1024", "hnsw-ef2048", "hnsw-ef4096", "exact") for r in [rows[k]]]
table = {}
for l in (final / "final/report.md").read_text(encoding="utf-8").splitlines():
    c = [x.strip() for x in l.strip("|").split("|")]
    if len(c) > 2 and re.fullmatch(r"0\.\d+", c[1]): table[c[0]] = float(c[1])
# The example: a passage marked wrong that repeats the labelled answer.
r = next(r for r in csv.DictReader(open(final / "training/bm25-text-v2/review.csv", encoding="utf-8-sig")) if r["query_id"] == "1139263")
quote = "surface waves near the epicentre of the earthquake are responsible for the most damage"
assert quote in r["labelled_answer"] and quote in r["negative"], "quote must be in both passages"
print("same text:", r["labelled_answer"].replace(" ", "") == r["negative"].replace(" ", ""), len(r["labelled_answer"]), len(r["negative"]), r["negative_rank"])
Path("data/search.json").write_text(json.dumps(dict(speed=speed, mrr=table, example=dict(query=r["query"], quote=quote)), indent=1), encoding="utf-8")
print(json.dumps(speed), json.dumps(table, indent=0))
