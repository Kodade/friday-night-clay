# Friday Night Clay build plan

[Game design](../README.md) · [Milestones](https://github.com/Kodade/friday-night-clay/milestones) · [Contributor guide](../AGENTS.md)

## Current status

- [x] M0 scaffold and launch checks
- [x] M1 playable solo handling and [scripted twenty-lap session](features/solo-handling/README.md)
- [x] M2 [ordered timing and saved personal-best ghost](features/timing-ghost/README.md)
- [ ] Human twenty-lap feedback, keyboard and physical pad evaluation, frame pacing on hardware

## First decision to test

The water truck pulls off a quarter-mile oval just before sunset. The bottom is fast in hot laps. By the feature it has gone slick, and a strip of loose clay by the wall might be worth two tenths.

Start with **solo handling**. Drive one modified at Palmetto. Initiate, sustain and catch a slide, run low and high lines, spin and reset. Document a twenty-lap handling session. Use simple geometry until the central interaction is convincing. Collect a reproducible playtest before adding content.

## Delivery order

| ID | Deliverable | Depends on | Done when |
| --- | --- | --- | --- |
| M0 | Scaffold and acceptance checks | — | Launch the project and run scripts/accept.sh from a clean checkout. |
| M1 | Solo handling | M0 | Drive one modified at Palmetto. Initiate, sustain and catch a slide, run low and high lines, spin and reset. Document a twenty-lap handling session. |
| M2 | Timing and ghost | M1 | Validate ordered gates, reject shortcuts and reverse crossings, then race a saved personal-best ghost without collisions. |
| M3 | AI traffic | M2 | Race a small field through two-wide corners. Verify passing, contact recovery and restarts without persistent pileups. |
| M4 | Full race night | M3 | Advance through qualifying, heats, B-main and A-main. Test transfers, finishing order and a fresh second event. |
| M5 | Track evolution and setup | M4 | Run identical inputs on fresh and worn clay, measure the grip change by lane and demonstrate a setup change on track. |
| M6 | Regional season | M5 | Race all five ovals, account for repairs, payouts and points, then save and resume a championship locally. Smoke-test the desktop build. |

Use one issue and PR per gameplay milestone. Parallelize independent work inside a milestone after agreeing on shared data and ownership. Update the checklist and README as features become playable.

## Implementation

Godot 4.8 · GDScript · Desktop first

`project.godot` boots `scenes/main.tscn`. Keep scene composition in `scenes/`, vehicle math and rules in `scripts/` and headless tests in `tests/`. Use the physics tick for forces.

Treat steering, weight transfer, tire slip and throttle as inputs to a fixed physics tick. Sample grip by track distance and lane. Use ordered timing gates and immutable replay samples. Keep race control separate from the car so practice works without opponents.

Save versioned records locally. Verify empty, corrupt and older saves without overwriting recoverable data. Pause safely on lost focus. Use original assets and maintain [credits](../CREDITS.md).

## Acceptance

Run `scripts/accept.sh` in CI and locally. M0 checks project integrity. Expand coverage alongside each feature.

**M1 regression cases** — Repeat a corner at two throttle settings and record yaw, speed and slip. Test a recoverable slide, a spin and a clean reset. Get driver feedback on twenty consecutive solo laps before expanding the field.

**Playtest** — Keyboard and analog controller steering, throttle, brake and a track reset. Tune steering response separately for each device. Start with a chase camera that lets the driver see the exit while sideways. Try a fresh start, pause and resume, failure and immediate retry. Record what felt controllable, what failed and the precise steps to reproduce it. Check frame pacing on real hardware before expanding visual effects.

Target macOS, Windows and Linux. A later web edition at `clay.kodade.com` depends on measured browser performance. Release packaging, public deployment and DNS are separate decisions.
