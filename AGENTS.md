# Friday Night Clay

Race dirt modifieds under the lights and find the fast line as the clay changes. M2 [timed solo practice and the personal-best ghost](docs/features/timing-ghost/README.md) are playable. See the [handling session](docs/features/solo-handling/README.md) for evidence and outstanding driver checks. Start with [the handoff](docs/HANDOFF.md) and verify the [milestone plan](docs/PLAN.md) against current issues and source.

## Local workflow

Install the standard Godot 4.8 stable editor and put `godot` on PATH.

```sh
godot --editor --path .
# Or run directly
godot --path .
scripts/accept.sh
```

`scripts/accept.sh` imports the project, runs headless scene, handling, timing and save regressions and boots the main scene for a few frames. Test driving feel and packaging separately.

## Architecture

Follow the [design guide](DESIGN.md) for the track, car, camera, HUD and web page. The oval runs counterclockwise with the infield on the driver's left.

`project.godot` boots `scenes/main.tscn`. Keep scene composition in `scenes/`, vehicle math and rules in `scripts/` and headless tests in `tests/`. Use the physics tick for forces.

Treat steering, weight transfer, tire slip and throttle as inputs to a fixed physics tick. Sample grip by track distance and lane. Use ordered timing gates and immutable replay samples. Keep race control separate from the car so practice works without opponents.

## Review

- Repeat a corner at two throttle settings and record yaw, speed and slip. Test a recoverable slide, a spin and a clean reset. Get driver feedback on twenty consecutive solo laps before expanding the field.
- Extend `scripts/accept.sh` as behavior lands. Keep checks reproducible on a clean clone.
- Record actual devices, resolution, performance and playtest observations separately from automated results.
- Preserve single-player offline operation, local saves and MIT distribution. Keep runtime assets local and record their provenance.
- Work in this repository alone. Keep credentials, signing, hosting and releases out of gameplay changes.
