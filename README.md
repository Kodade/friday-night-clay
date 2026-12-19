![The blue No. 37 slides through a left turn at Palmetto Speedway.](assets/brand/repo-header.png)

# Friday Night Clay

Race dirt modifieds under the lights and find the fast line as the clay changes.

**Single-player** · Godot 4.8 · GDScript · Desktop first · [MIT](LICENSE)

> **Development status — M2 timing and ghost**
> Drive the No. 37 at Palmetto from source and race your saved personal best. Traffic and the rest of race night are planned. There is no published build yet.

The water truck pulls off a quarter-mile oval just before sunset. The bottom is fast in hot laps. By the feature it has gone slick, and a strip of loose clay by the wall might be worth two tenths.

## Planned race night

1. Unload a used modified, run hot laps and qualify for a heat. Learn to rotate the car on entry and catch the slide with throttle and countersteer.
2. Read the changing surface. Try the short way around the bottom or carry speed against the outside cushion.
3. Transfer from a heat or fight through the B-main for a place in the A-main. Race local computer drivers for points and prize money.
4. Repair bent parts, tune gearing, stagger, springs and shocks, then tow to the next track. Build a season around fictional sponsors and a regional points chase.

### Planned regional circuit

| Speedway | Length | Driving problem |
| --- | --- | --- |
| Palmetto Speedway | ¼ mile | Tight, flat corners and a short exit |
| Orange County Clay | ⅜ mile | Carry momentum on high banking |
| Blackwater Raceway | ⅓ mile | Adapt to uneven changes in grip |
| Cypress Bowl | ½ mile | Set up a pass over a long straight |
| County Line Speedway | ¼ mile | Leave room on a narrow groove |

## Feel and controls

Hand-painted numbers, exposed front suspension, a clay-covered visor, lit dust, chain-link fences and old wooden grandstands. Let engine load, tire scrub and clay hitting the body communicate grip. Keep the next corner visible through dust.

**Solo controls** — Steer with A/D or left/right, accelerate with W or up and brake with S or down. R resets. Esc or P pauses and resumes. On the first connected controller use the left stick, RT for gas, LT for brake, Y for reset and Start for pause. Returning to the window requires explicit resume.

Start around 40 mph. Turn left toward the pale tires, ease off the gas and tap right as the rear steps out. Roll back onto the throttle as the car straightens. See the [handling session](docs/features/solo-handling/README.md) for test inputs and results.

Cross the checkered stripe counterclockwise. LAP counts completed valid laps. The pale blue ghost runs your fastest lap and disappears when it finishes. Reset to retry or cross forward after an invalid lap to start fresh. See [timing and local records](docs/features/timing-ghost/README.md).

See the [design guide](DESIGN.md) for the car, track, lighting and interface. The [chase camera and HUD illustration](assets/brand/hot-laps.png) shows the target view with example lap times. The [social image](assets/brand/friday-night-clay-social.png) is ready for link previews.

## Run solo practice

Install the standard Godot 4.8 stable editor and put `godot` on PATH. From the repository root run

```sh
godot --editor --path .
# Or run directly
godot --path .
scripts/accept.sh
```

`scripts/accept.sh` imports the project, runs headless scene, handling, timing and save regressions and boots the main scene for a few frames. Test driving feel and packaging separately.

## Roadmap

- **M1** · Solo handling
- **M2** · Timing and ghost
- **M3** · AI traffic
- **M4** · Full race night
- **M5** · Track evolution and setup
- **M6** · Regional season

See the [build plan](docs/PLAN.md) for dependencies, the [issue tracker](https://github.com/Kodade/friday-night-clay/issues) for active work and the [orchestrator handoff](docs/HANDOFF.md) to start development.

## Technical direction

Treat steering, weight transfer, tire slip and throttle as inputs to a fixed physics tick. Sample grip by track distance and lane. Use ordered timing gates and immutable replay samples. Keep race control separate from the car so practice works without opponents.

Target macOS, Windows and Linux. A later web edition at `clay.kodade.com` depends on measured browser performance. Keep saves and records on the player's device. No sign-in, multiplayer, telemetry or game server. Bundle runtime resources locally.

## Contributing and license

Read [AGENTS.md](AGENTS.md) for the project layout and checks. Include a repeatable test and describe the playtest in each gameplay PR.

Original project code and assets use the [MIT license](LICENSE). Use original designs, sounds and names. Document imported material, sources and redistribution terms in [credits](CREDITS.md).
