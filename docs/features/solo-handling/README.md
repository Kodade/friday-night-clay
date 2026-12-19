# Palmetto solo handling

Run `godot --path .` from the checkout with Godot 4.8 stable. The No. 37 starts on the front straight facing turn one’s blue water tower. Keep the tires to your left and the wall to your right. Look for red silos on the approach to turn three.

| Input | Keyboard | First controller |
| --- | --- | --- |
| Steer | A/D or left/right | Left stick |
| Throttle / brake | W/S or up/down | RT / LT |
| Reset on front straight | R | Y |
| Pause or resume | P or Esc | Start |

Steering moves through 3.4 units per second on keys and 7.5 on the stick, with a 12% stick dead zone and a softened center. Try short taps at 40 mph. Stay a few metres off the inside tires for ten laps, then carry the car higher for ten. Increase throttle mid-turn to push the tail out. Lift and steer right briefly to catch it. Holding full left and full throttle from a fast entry should spin the car. Reset and check that the car, instruments and camera settle immediately. Switch apps while moving and return. The car should wait for explicit resume.

## Reproducible session

Run `scripts/accept.sh`. The following results came from Godot 4.8 stable on the M2 Air. The test driver uses the same 60 Hz Drive.step as the game. It adjusts steering and throttle from lane error, predicted tangent and speed. It never sets position, speed or heading. The 402.336 m centerline joins two 38 m radius semicircles with equal straights. The surface is 18 m wide with fixed grip. Both edges constrain the car continuously, including gaps between tire markers.

- One standing start, 20 consecutive counterclockwise circuits, 40 corner midpoint crossings, zero edge contacts. Target offsets were 4 m inside for ten laps and 4 m outside for ten. Peak absolute offset was 4.40 m. Crossings exist only in the test.
- For each turn-one probe accelerate straight for 150 ticks, then steer 68% left for 60 ticks. Yaw is chassis rotation from the starting heading. Slip is chassis heading minus travel direction.

| Throttle | Yaw | Speed | Slip |
| --- | --- | --- | --- |
| 35% | 44.8° | 19.82 m/s | 10.1° |
| 95% | 50.3° | 24.26 m/s | 24.7° |

From the same entry, 58% left and 80% gas held slip above 10° for the last 40 of 75 ticks, ending at 17.1°. Full left and full gas for 45 ticks produced 30.1°. Lifting and applying 60% right for 44 ticks reduced that to −1.6° without contact. Staying at full left and full throttle instead triggered a spin on tick 68 before contact. After 45 more ticks coasting the chassis had rotated 229° with three contact ticks. The scene check resets during a spin and exercises focus loss and resume.

For the recovery check, hold full throttle throughout. Drive straight for 120 ticks, steer fully left for 166, then straighten. At tick 321 the car was moving at 13.79 m/s with 13.1° of slip and 4,255 RPM. It reached 15.97 m/s at tick 381 without a reset. The scene test also rejects Start and Y from an unconnected controller.

The arcade model limits the rate at which grip redirects velocity. Throttle reduces available grip and braking shifts load forward. RPM estimates engine speed from road speed, throttle and slip using a fixed ratio. Track, car, shading and instruments are original procedural Godot geometry and drawing with built-in type.

## Visual check and gaps

With a graphical display run each command separately. Inspect the PNGs in `/tmp/palmetto-<width>-<sample>.png` on macOS.

```sh
godot --resolution 1280x720 --script tests/frames.gd
godot --resolution 1920x1080 --script tests/frames.gd
```

Inspected the M2 compatibility renderer at both sizes. The turn-one slide (210) shows the inside markers and open clay ahead. On the high line (370) the inside tires approach the left edge while the wall stays clear of the camera. Sample 733 shows the silos. The tower top crops close to turn one.

At 1280 × 720, drive straight at full throttle for 321 ticks and brake for 180, then reset and repeat with 340 and 110. The smoke test projects the body and wheel bounds every tick and checks that the camera stays inside the fence. Both rendered stops showed the whole car, with the rear number at y = 525 and 571 px respectively. A separate sweep of 290 through 370 throttle ticks followed by 200 braking ticks left at least 14 px of clearance throughout.

The scripted run establishes repeatability. Human twenty-lap feedback, physical keyboard and pad feel, frame pacing and other platforms remain unverified. This pass is silent and uses no dust, shake or speed zoom. Record device, resolution, missed catches and corner visibility during the driver session before adding traffic.
