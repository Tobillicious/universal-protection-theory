# The Fence

*A plain guide to the paper. It follows on from [Keep the Future Open](../keep-the-future-open/README.md).*

## The idea in one minute

A train driver has to keep holding a safety handle. Let go, for any reason, and the train brakes. Nobody has to press stop. **Stopping is what happens when nothing else does.**

We'd like the same for a powerful AI: it runs only while a separate, very simple device keeps getting fresh permission.

But there's a catch. Think of a dam above a town. Cut the controller's power while the gate is shut, and the gate stays shut, the rain keeps falling and the town floods. The switch worked perfectly and the town was lost.

***Off is an action too.*** Before relying on an off switch, ask what happens next when you use it, and what can happen while it takes effect.

## What we proved

A computer proof checker (Lean) confirmed each of these:

1. **The AI doesn't have to cooperate.** If a gate swaps every unsafe request for a safe one, protection doesn't depend on what the AI asks for.
2. **Permission that runs out really does run out.** Once permission stops, power ends within a fixed time, however messages are delayed or repeated.
3. **An off switch can itself be the harm.** Even an instant, perfect one.
4. **There's an exact test for whether a slow off switch is good enough.** We call it having *room*.

## What we measured

| How long the fence takes to act | States where the cut is sure to work |
|---|---|
| instant | 100% |
| one step | 53% |
| two steps | 9% |
| three steps | under 1% |

(2,000 small random worlds, in the kindest case, where "off" freezes everything.)

![A slower fence needs more room](fig-room.png)

For the dam, what "off" *does* mattered more than how fast it was. If a power cut leaves the gate shut, no speed is fast enough. If a power cut opens the gate, a quick enough fence works.

## What this does not show

- No hardware was built. Every physical number is still unknown.
- It assumes the AI has no other way out, such as copies elsewhere or people it can persuade.
- Someone still holds the permission. A fence moves trust to them. It doesn't remove it.
- Fencing something that matters in its own right has a cost. The paper doesn't weigh it.
- The ingredients are old: fail-safe engineering, expiring permission, simple controllers overruling complex ones. The paper credits them.
- No human expert has reviewed it yet.

## Check it yourself

```sh
lean Fence.lean           # a few seconds, needs Lean 4 (4.35.0 used)
python3 experiment.py     # a few seconds
python3 relay_model.py    # a minute or two: searches 1,095,183 states
```

Tobias Croydon-McRae, Whāingaroa Raglan, Aotearoa New Zealand. CC BY 4.0. Claude (Anthropic) wrote the proofs, code and draft text at the author's direction.
