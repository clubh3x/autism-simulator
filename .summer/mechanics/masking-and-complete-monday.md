# Mechanic: Masking and completing Monday

## Input

At each encounter, the player can select a choice labelled `MASK -N ENERGY` or one of three non-masking responses. After the third encounter, the active Home stop completes Monday. The summary offers Restart Monday.

## Response and feedback

- A masking choice deducts its displayed energy cost exactly once, then applies its social, sensory, and stability effects.
- If current energy is below the cost, that choice is visibly disabled and says `NOT ENOUGH ENERGY`.
- The state model independently rejects unaffordable, disabled, or duplicate selections.
- Consequence text and resource bars update immediately.
- The end screen reports final resources, encounters handled, and total mask uses.

## Failure modes

Running low on energy does not end the game. It removes masking as an available response while leaving the three direct alternatives available. Every valid response continues the route home.

## Strategic depth

Masking can protect social bandwidth but consumes energy and may still increase sensory load or reduce stability. Direct, honest, opting-out, and nonverbal responses preserve different resources. There is no universally correct route.

## Tunables

- Break room mask cost: 8 energy
- Lunch mask cost: 10 energy
- Grocery mask cost: 6 energy
- Resource values clamp from 0 to 100
- Three encounters must be resolved to reach the end summary

## Deferred feedback

Audio, animation, sensory distortion, and final character/environment art remain intentionally deferred to the presentation pass.
