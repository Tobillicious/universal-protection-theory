# Keep the Future Open

**Start here if you are new to this project.** No maths needed until the end.

Published on Zenodo: [doi.org/10.5281/zenodo.25548928](https://doi.org/10.5281/zenodo.25548928)

## The idea in one minute

You look after a dam above a town. Holding water makes power, which is your job. Each day it rains 0, 1 or 2 levels. The town floods above level 5. You can order the gate open, but the order takes a day to work.

A rule that sounds careful: *never do anything that could flood the town tomorrow.*

That rule floods the town. At level 3 with the gate closed, waiting one more day is fine tomorrow. But the water may reach 5 with the gate still closed, and then no order can arrive in time.

A better rule: ***never do anything after which you could no longer promise to keep the town safe.***

![Map of the dam: at levels 4 and 5 with the gate closed it is too late to guarantee safety](fig-dam.png)

That is the whole idea. It doesn't tell an AI what to want. It says what must stay possible while the AI goes after whatever it wants.

## What we proved

A computer proof checker (Lean) confirmed each of these, with nothing assumed beyond the definitions:

1. **You're never stuck.** While the promise can be kept, there is always a permitted action.
2. **It works for every goal.** The protection doesn't depend on what the AI wants.
3. **Nothing cleverer exists.** Where this rule can't promise safety, no strategy can.
4. **It isn't bossy.** It never forbids an available action from which safety could still be promised.
5. **There's a catch, and we proved that too.** The rule has to know everything that can really happen. Miss one possibility and the promise can break.

## What we measured

We made 2,000 small random worlds, each with something that could be lost for good.

| The AI... | Worlds where it could cause the loss |
|---|---|
| only follows its goal | 83% |
| also checks one step ahead | 13% |
| uses the protection rule | **0%** |
| uses the rule, but each possible outcome has a 1% chance of being missing from its picture of the world | about 3% |

The rule cost about 15% of the reward the goal-only AI earned.

One more finding from the dam: if the flood also ends the dam keeper's own pay, plain self-interest already keeps the town safe. In this example the rule matters when the harm lands on **someone else**.

## What this does not show

- It does not prove AI will be safe. Someone has to build the rule in and make sure it can't be bypassed.
- It does not tell you how to know "everything that can really happen" in real life. That is the hard part.
- It does not decide what deserves protecting. People have to.
- The core idea is not new. Engineers know it as a *viability kernel* or a *safety shield*. The paper credits them.
- The worlds we tested are tiny and made up.
- No human expert has reviewed it yet.

## Check it yourself

```sh
lean ProtectionFilter.lean      # a few seconds, needs Lean 4 (4.35.0 used)
python3 experiment.py           # about a minute, needs numpy
```

Lean should print "does not depend on any axioms" seven times.

| File | What it is |
|---|---|
| [`paper.pdf`](paper.pdf) | The full paper, 6 pages |
| [`ProtectionFilter.lean`](ProtectionFilter.lean) | The proofs |
| [`experiment.py`](experiment.py) | The dam and the random worlds |
| [`results.json`](results.json), [`results-seed7.json`](results-seed7.json) | Results of both runs |
| [`dam.html`](dam.html) | Play the dam keeper (download and open in a browser) |

## Two papers that follow on

- **[The Fence](../the-fence/README.md)**: what if the AI won't follow the rule? *Off is an action too.*
- **[When the Model Might Be Wrong](../when-the-model-is-wrong/README.md)**: what if your picture of the world has gaps? *Learn the rule, not the spot.*

## Reading the rest of the repository

This folder stands on its own. It needs none of the wider Universal Protection Theory (UPT), and it doesn't prove it. If you go on to read UPT, these are the words you will meet:

| Word | In plain English | What the Lean code says |
|---|---|---|
| **G** | Guardian: the choice that protects | Depends on the file. Often "nothing maps everyone to nothing" |
| **E** | Ender: the choice that destroys | `AbsoluteEnder P := P → Empty`, a function sending every member of `P` to an empty type |
| **"Absolute evil is impossible"** | A statement about logic, **not** a promise that harm can't happen | No such function exists when `P` has a member. The code separately says lesser evil exists |
| **Koru** | Change that keeps every individual distinct | A step that never merges two different things into one |
| **X3** | Six duties owed to each individual | Continuity, authorisation, freedom, restraint, maximality, provenance |
| **Coverage** | The model includes everything that really happens | The same premise as number 5 above |
| **THE LAW** | *If* a world meets a named list of conditions, all six duties hold in it | A theorem about a structure whose conditions include coverage, and that recorded duties are really met |
| **"THE LAW HOLDS"** | The conditions don't contradict each other | A mathematical example meets them. The file says it is **not** "an empirical claim" about physical spacetime |

**Found a mistake? That is the most useful thing you can send us.** Please [open an issue](https://github.com/Tobillicious/universal-protection-theory/issues).

---
Tobias Croydon-McRae, Whāingaroa Raglan, Aotearoa New Zealand. CC BY 4.0. Claude (Anthropic) wrote the proofs, code and draft text at the author's direction.
