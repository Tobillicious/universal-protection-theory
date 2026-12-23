# When the Model Might Be Wrong

*A plain guide to the paper. It follows on from [Keep the Future Open](../keep-the-future-open/README.md).*

## The idea in one minute

You've started work at a dam above a town, and you've never seen heavy rain. Your rule is good: *never do anything after which you could no longer promise to keep the town safe.* But you worked it out believing it only ever drizzles.

One day it pours, and the town survives. What do you write down?

- "Heavy rain can happen **when the water is at level 1**."
- "Heavy rain can happen."

| The keeper... | Chance the town has flooded by day 1,000 |
|---|---|
| never learns | 100% |
| learns "it can happen *here*" | 100% |
| learns "it can happen *anywhere*" | **25%** (3% with a taller dam) |

***Learn the rule, not the spot.***

![Same surprise, two lessons](fig-dam-learning.png)

## If someone gives you several forecasts and one is right

| With eight forecasts, you... | Worlds where you can promise safety | Promises that turn out false |
|---|---|---|
| pick one and hope | 98% | 73% |
| prepare for all of them | 39% | 0% |
| prepare for all, and cross off each one the weather rules out | **68%** | 0% |

We proved in Lean that the last two always protect if one forecast is right, that crossing off never loses you a promise, and that it can win you new ones.

**This idea is not ours.** Nathan Fulton and André Platzer published it in 2019, in [Verifiably Safe Off-Model Reinforcement Learning](https://doi.org/10.1007/978-3-030-17462-0_28), for far richer systems. We checked a small version and measured it.

## What this does not show

- Somebody still has to supply the right forecast. A longer list is likelier to include it, and leaves you less you can promise.
- "It can happen anywhere" is a safe lesson at the dam. Elsewhere it might be the wrong one, and we don't say how a machine should tell.
- The worlds are tiny and made up. The percentages describe them and nothing else.
- No human expert has reviewed it yet.

## Check it yourself

```sh
lean ManyModels.lean      # a few seconds, needs Lean 4 (4.35.0 used)
python3 experiment.py     # under a minute, needs numpy
```

Tobias Croydon-McRae, Whāingaroa Raglan, Aotearoa New Zealand. CC BY 4.0. Claude (Anthropic) wrote the proofs, code and draft text at the author's direction.
