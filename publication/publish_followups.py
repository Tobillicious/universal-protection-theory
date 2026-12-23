#!/usr/bin/env python3
"""Zenodo: version 1.1 of Keep the Future Open, plus its two companion papers.

python3 publish_followups.py --check                 offline: files and metadata only
ZENODO_TOKEN=... python3 publish_followups.py        make three private drafts, verify checksums
ZENODO_TOKEN=... python3 publish_followups.py --publish   the same, then publish (permanent)
"""
import hashlib, json, os, pathlib, sys, urllib.request
API, HERE = "https://zenodo.org/api/deposit/depositions", pathlib.Path(__file__).parent
FIRST = "25548928"
AI = "Claude (Anthropic) wrote the proofs, code and draft text at the author's direction. Not peer reviewed."
def meta(title, version, words, text):
    return {"title": title, "upload_type": "publication", "publication_type": "preprint", "publication_date": "2026-12-23",
            "access_right": "open", "license": "cc-by-4.0", "version": version, "language": "eng", "description": text,
            "creators": [{"name": "Croydon-McRae, Tobias", "affiliation": "Independent researcher, Aotearoa New Zealand"}],
            "keywords": ["AI alignment", "AI safety", "shielding", "formal verification", "Lean 4"] + words}
REPO = {"identifier": "https://github.com/Tobillicious/universal-protection-theory", "relation": "isSupplementedBy", "scheme": "url"}
FP = {"identifier": "10.1007/978-3-030-17462-0_28", "relation": "cites", "scheme": "doi"}
JOBS = [
 ("keep-the-future-open", ["paper.pdf", "paper.tex", "README.md", "ProtectionFilter.lean", "experiment.py", "figures.py", "results.json",
   "results-seed7.json", "dam.html", "fig-dam.png", "fig-dam.pdf", "fig-agents.pdf", "fig-coverage.pdf"],
  meta("Keep the Future Open: A Protection Filter that Holds for Every Goal, Checked in Lean and Tested on Small Worlds", "1.1",
   ["viability kernel", "safe reinforcement learning"],
   "<p>How can we keep an AI from causing a loss that cannot be undone, when we do not know what goal it will end up with? This preprint studies a "
   "protection filter: before the agent chooses, remove every action after which safety can no longer be guaranteed.</p><p>Seven axiom-free Lean 4 theorems show that "
   "the filter always leaves an action, protects whatever the goal, cannot be beaten by a cleverer strategy, and forbids no more than it must, provided its model covers "
   "everything that can really happen. In 2,000 random small worlds a protected loss was possible in 83% for a goal-only agent, 13% with a one-step check and none with "
   "the filter, rising to about 3% when each outcome had a 1% chance of being missing from the model.</p><p>Version 1.1 cites and discusses Fulton and Platzer, "
   "Verifiably Safe Off-Model Reinforcement Learning (2019), which version 1.0 should have cited, and points to two companion papers. No theorem, experiment or number "
   "has changed. The filter is a known object (a viability kernel, or safety shield). The paper does not show that AI will be safe and does not establish the wider "
   "Universal Protection Theory. " + AI + "</p>")),
 ("the-fence", ["paper.pdf", "paper.tex", "README.md", "Fence.lean", "experiment.py", "relay_model.py", "figures.py", "results.json",
   "results-seed7.json", "relay_results.json", "fig-room.pdf", "fig-room.png"],
  meta("The Fence: Off Is an Action Too. Stopping an Agent that Will Not Cooperate", "1.0", ["fail-safe design", "off switch", "AI control"],
   "<p>A safety rule helps only if the agent cannot step around it. Following fail-safe engineering, the fence makes off the resting state and lets power flow only "
   "while fresh permission keeps arriving. Lean 4 proofs show that behind a gate with a safe fallback protection does not depend on what the agent asks for, and that "
   "power ends within a fixed time after permission stops.</p><p>Cutting the power is itself an action and can cause the loss. We define the room a state needs for a "
   "fence that takes n steps to act and prove that it is exactly what is needed. In 2,000 random worlds the share of states with enough room fell from 100% for an instant "
   "fence to 53% for a delay of one step and 9% for two.</p><p>No hardware was built or tested, and every physical number is unknown. " + AI + "</p>")),
 ("when-the-model-is-wrong", ["paper.pdf", "paper.tex", "README.md", "ManyModels.lean", "experiment.py", "figures.py", "results.json",
   "results-seed7.json", "fig-candidates.pdf", "fig-candidates.png", "fig-dam-learning.pdf", "fig-dam-learning.png"],
  meta("When the Model Might Be Wrong: Guessing, Caution and Learning in a Protection Filter", "1.0", ["model uncertainty", "safe reinforcement learning"],
   "<p>What should a safety filter do when its picture of the world may be wrong? With several candidate models, one of them right, we compare guessing one, believing all, "
   "and dropping each when the world contradicts it. The third is the central idea of Fulton and Platzer (2019). A small finite version is proved in Lean 4 and measured "
   "on 2,000 random worlds.</p><p>When no candidate is right, adding surprises to the model one at a time barely helped. A dam example suggests why: a keeper who learns "
   "that heavy rain can happen here floods the town as surely as one who learns nothing, while a keeper who learns that it can happen anywhere cuts the chance from "
   "certainty to 25%.</p><p>The worlds are small and synthetic. " + AI + "</p>")),
]
for folder, files, _ in JOBS:
    gone = [f for f in files if not (HERE / folder / f).is_file()]
    if gone: sys.exit(f"{folder}: missing {gone}")
if "--check" in sys.argv: print("all files present"); sys.exit()
TOKEN = os.environ.get("ZENODO_TOKEN") or sys.exit("Set ZENODO_TOKEN first.")
def call(method, url, data=None, kind="application/json"):
    q = urllib.request.Request(url, data=data, method=method, headers={"Authorization": "Bearer " + TOKEN, "Content-Type": kind})
    with urllib.request.urlopen(q, timeout=60) as r: b = r.read(); return json.loads(b) if b else None
drafts = []
for folder, files, m in JOBS:
    if folder == "keep-the-future-open":
        d = call("GET", call("POST", f"{API}/{FIRST}/actions/newversion")["links"]["latest_draft"])
        for f in d["files"]: call("DELETE", f"{d['links']['self']}/files/{f['id']}")
    else: d = call("POST", API, b"{}")
    for f in files:
        body = (HERE / folder / f).read_bytes(); up = call("PUT", f"{d['links']['bucket']}/{f}", body, "application/octet-stream")
        if up["checksum"] != "md5:" + hashlib.md5(body).hexdigest(): sys.exit(f"checksum mismatch: {folder}/{f}")
    drafts.append((folder, d, m, d["metadata"]["prereserve_doi"]["doi"])); print("uploaded", folder, len(files), "files")
for folder, d, m, doi in drafts:                         # link the three to one another
    m["related_identifiers"] = [REPO, FP] if folder != "the-fence" else [REPO]
    m["related_identifiers"] += [{"identifier": o, "relation": "references", "scheme": "doi"} for _, _, _, o in drafts if o != doi]
    call("PUT", d["links"]["self"], json.dumps({"metadata": m}).encode()); print("draft", folder, doi, d["links"]["html"])
if "--publish" in sys.argv:
    for folder, d, _, doi in drafts: print("published", folder, call("POST", d["links"]["publish"])["doi"])
