![The blue No. 37 slides through a left turn at Palmetto Speedway.](assets/brand/repo-header.png)

# Friday Night Clay

Race dirt modifieds under the lights and find the fast line as the clay changes.

**Single-player** · Godot 4.8 · GDScript · Desktop first · [MIT](LICENSE)

> **Development status — M0**
> The starter scene and automated checks are ready. Gameplay below is the design for upcoming milestones. There is no published build yet.

The water truck pulls off a quarter-mile oval just before sunset. The bottom is fast in hot laps. By the feature it has gone slick, and a strip of loose clay by the wall might be worth two tenths.

## How a session plays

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

**Proposed controls** — Keyboard and analog controller steering, throttle, brake and a track reset. Tune steering response separately for each device. Start with a chase camera that lets the driver see the exit while sideways.

See the [design guide](DESIGN.md) for the car, track, lighting and interface. The [chase camera and HUD illustration](assets/brand/hot-laps.png) shows the target view with example lap times. The [social image](assets/brand/friday-night-clay-social.png) is ready for link previews.

## Run the scaffold

Install the standard Godot 4.8 stable editor and put `godot` on PATH. From the repository root run

```sh
godot --editor --path .
# Or run directly
godot --path .
scripts/accept.sh
```

`scripts/accept.sh` imports the project, runs a headless scene test and boots the main scene for a few frames. Test driving feel and packaging separately.

## First playable build

Drive one modified at Palmetto. Initiate, sustain and catch a slide, run low and high lines, spin and reset. Document a twenty-lap handling session.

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
