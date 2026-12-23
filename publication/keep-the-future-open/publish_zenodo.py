#!/usr/bin/env python3
"""Deposit this folder on Zenodo.

ZENODO_TOKEN=... python3 publish_zenodo.py            create a private draft
ZENODO_TOKEN=... python3 publish_zenodo.py --publish  create it and publish (permanent)
"""
import json, os, pathlib, sys, urllib.request
API, HERE = "https://zenodo.org/api", pathlib.Path(__file__).parent
TOKEN = os.environ.get("ZENODO_TOKEN") or sys.exit("Set ZENODO_TOKEN first.")
FILES = ["paper.pdf", "paper.tex", "README.md", "ProtectionFilter.lean", "experiment.py", "figures.py", "results.json",
         "results-seed7.json", "dam.html", "fig-dam.png", "fig-dam.pdf", "fig-agents.pdf", "fig-coverage.pdf"]
META = {"title": "Keep the Future Open: A Protection Filter that Holds for Every Goal, Checked in Lean and Tested on Small Worlds",
  "upload_type": "publication", "publication_type": "preprint", "publication_date": "2026-12-23", "access_right": "open",
  "license": "cc-by-4.0", "version": "1.0", "language": "eng",
  "creators": [{"name": "Croydon-McRae, Tobias", "affiliation": "Independent researcher, Aotearoa New Zealand"}],
  "keywords": ["AI alignment", "AI safety", "shielding", "viability kernel", "formal verification", "Lean 4", "safe reinforcement learning"],
  "related_identifiers": [
    {"identifier": "10.5281/zenodo.24416194", "relation": "references", "scheme": "doi"},
    {"identifier": "https://github.com/Tobillicious/universal-protection-theory", "relation": "isSupplementedBy", "scheme": "url"}],
  "description": "<p>How can we keep an AI from causing a loss that cannot be undone, when we do not know what goal it will end up with? "
    "This preprint studies a protection filter: before the agent chooses, remove every action after which safety can no longer be guaranteed.</p>"
    "<p>Seven Lean 4 theorems, none using axioms, show that the filter always leaves an action, protects whatever the goal, cannot be beaten by a cleverer strategy, "
    "and forbids no more than it must, provided its model covers everything that can really happen. In 2,000 random small worlds a protected loss was possible in 83% "
    "for a goal-only agent, 13% with a one-step check and none with the filter, rising to about 3% when each outcome had a 1% chance of being missing from the model.</p>"
    "<p>The filter is a known object (a viability kernel, or safety shield). The experiments are small and synthetic. The paper does not show that AI will be safe and does not "
    "establish the wider Universal Protection Theory. Not peer reviewed. Start with README.md for a plain-language guide. "
    "Claude (Anthropic) wrote the proofs, code and draft text at the author's direction.</p>"}
def call(method, url, data=None, kind="application/json"):
    q = urllib.request.Request(url, data=data, method=method, headers={"Authorization": "Bearer " + TOKEN, "Content-Type": kind})
    with urllib.request.urlopen(q, timeout=60) as r: return json.load(r)
missing = [f for f in FILES if not (HERE / f).exists()]
if missing: sys.exit(f"Missing: {missing}")
d = call("POST", f"{API}/deposit/depositions", json.dumps({"metadata": META}).encode())
for f in FILES:
    call("PUT", f"{d['links']['bucket']}/{f}", (HERE / f).read_bytes(), "application/octet-stream"); print("uploaded", f)
print("Draft:", d["links"]["html"], "| reserved DOI:", d["metadata"]["prereserve_doi"]["doi"])
if "--publish" in sys.argv:
    print("Published:", call("POST", d["links"]["publish"])["doi_url"])
