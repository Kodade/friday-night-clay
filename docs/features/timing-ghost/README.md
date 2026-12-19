# Palmetto timing and ghost

Run `godot --path .`. Accelerate from the stripe with W or RT. Drive counterclockwise through the east turn midpoint, back straight midpoint, west turn midpoint and checkered finish. Each gate covers both grooves. LAP counts valid finishes in this session. CURRENT, LAST and BEST show seconds to three decimals. VS BEST subtracts the updated best from the last valid time, so a new record reads +0.000. A dash means no reading yet.

The clock starts on forward departure from rest. Each 60 Hz step checks the car center against the clay edges and the four ordered quadrants. A reverse gate crossing, off-track point, jump over 1 m in one tick or exhausted recording invalidates the attempt. A forward finish clears INVALID and starts a fresh attempt without awarding a lap. R or Y returns to the stripe and keeps session results. P, Esc, Start and focus loss freeze driving, timing and playback until explicit resume.

A finish splits the physics tick at the interpolated crossing. Both laps share that pose. Samples store elapsed seconds, position, chassis heading and steering. The translucent car has no physics body. Playback interpolates by lap time, hides after the best finishes and restarts on the next attempt. A slower lap leaves the replay alone.

## Local record

Only the fastest valid lap persists in `user://palmetto.pb`. Version 1 has a 20-byte header (FNCP, version, sample count and double-precision seconds) and 24 bytes per sample (double time and four floats). The 18,002-sample limit allows about five minutes. The loader checks size, version, finite values, cadence, pose changes, course continuity, crossing order and duration. The game writes and verifies a candidate in a unique sibling directory. It renames that directory to `palmetto.pb.lock` before checking the current record and replacing a slower lap. On local filesystems a rename cannot displace a nonempty directory, so only one game can publish at a time.

A save retries for up to 40 ms of contention. A timeout leaves the new best in that session only. If the game exits during a save, the next writer can remove an empty lock immediately. After 60 seconds it can move an abandoned candidate to `palmetto.pb.lock.<timestamp>-<nonce>.tmp` for manual recovery. The unique filename prevents a resumed writer from publishing after losing its lock. Interrupted staging directories are ignored. Recovery never promotes an unfinished save automatically.

An empty, damaged or unsupported file stays untouched. New bests then last for the session only. Close the game and move the file aside for recovery before starting a fresh record. Headless launches and capture scripts disable player records. The timing test supplies a unique temporary path.

## Repeatable checks

Run `scripts/accept.sh` with Godot 4.8 stable. On an Apple M2 Air, the scripted driver fed steering and throttle through the main scene and matched an independent car with no ghost every tick. Three consecutive laps had zero contacts.

| Lane target | Speed target | Time | Saved samples |
| --- | --- | --- | --- |
| 4 m outside, standing start | 17 m/s | 26.021 s | 1,563 |
| 4 m inside | 18 m/s | 21.133 s | 1,270 |
| 4 m outside | 17 m/s | 25.040 s | 1,270 |

The test reloads the scene, compares the whole saved replay, checks the rendered transform at four simulated seconds and exercises pause, focus, reset and expiry. Synthetic cases cover gate jitter, skips, reversals, shortcuts, fractional finishes, recovery and the sample cap. Two headless processes race 21.133 s and 26.021 s replays 15 times each on empty slots and slots seeded at 30.5 s. The test also checks timeout and stale candidate recovery. Storage cases include stale and incomplete replacements, nonfinite data, duplicated times, truncation and older and newer versions.

With a display, run each command separately.

```sh
godot --resolution 1280x720 --script tests/ghost_frames.gd
godot --resolution 1920x1080 --script tests/ghost_frames.gd
```

Inspect `/tmp/palmetto-ghost-<width>-<sample>.png`. This driver runs 3 m inside at 18 then 16 m/s. The stripe frame shows the approach to the finish. Frames 150, 230 and 330 follow the ghost through turn one. The invalid frame injects a discontinuity. Both sizes on the Air compatibility renderer showed the timing plate clear of the corner and a cool blue ghost ahead. Human driving feedback, physical controller feel, sustained frame pacing, power loss during replacement and other platforms remain unverified.
