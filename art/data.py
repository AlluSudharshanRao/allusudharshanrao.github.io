"""Writes art/data.glsl from the recordings: six seconds of an H100's power and of the requests it was answering. Run from the site folder."""
import json
START, SPAN, FINS = 34.5, 6, 30
power = json.load(open("data/live-h100.json"))["power"]; requests = json.load(open("data/requests-h100.json"))
# One reading for every 0.1 s, then the higher of each two: one fin for every 0.2 s. The height is a share of 900 W.
watts = [min(power, key=lambda p: abs(p[0] - (START + i * .1 + .05)))[1] for i in range(FINS * 2)]
fins = [max(watts[i * 2:i * 2 + 2]) / 900 for i in range(FINS)]
# Requests that overlap go in different lanes.
free, marks = [-9] * 60, []
for start, length, *_ in requests:
    if start + length < START or start > START + SPAN: continue
    lane = next(i for i, t in enumerate(free) if t <= start); free[lane] = start + length + .12
    a, b = max(start, START) - START, min(start + length, START + SPAN) - START
    w = max((b - a) / SPAN * 104, 3); x = 28 + min(a / SPAN * 104, 104 - w); marks.append(f"vec4({x:.2f},{x + w:.2f},{42 + lane * 25:.1f},17.)")
open("art/data.glsl", "w").write(f"const int SPIKE={fins.index(max(fins))};\nconst float FIN[{FINS}]=float[{FINS}](" + ",".join(f"{f:.4f}" for f in fins) + f");\nconst int NREQ={len(marks)};\nconst vec4 REQ[{len(marks)}]=vec4[{len(marks)}](" + ",".join(marks) + ");\n")
print(len(marks), "requests,", round(min(watts)), "to", round(max(watts)), "W")
