# Friday Night Clay

![Friday Night Clay. The blue No. 37 slides past a packed grandstand under the floodlights at Palmetto Speedway.](assets/brand/repo-header.png)

At a quarter-mile track the next corner comes up fast. Even with the rear stepped out, the driver needs to see the inside marker, the outside cushion and a way off the turn. Those three landmarks take priority over dust, glare and instruments.

## Identity

- [No. 37 badge](assets/icons/mark.svg) — The door number sits on a cobalt panel with an orange offset shadow. Keep clear space around it equal to the width of the 7’s top stroke. At tab size, drop the shadow and fill the tile with blue.
- [Wordmark](assets/icons/wordmark.svg) — Cream FRIDAY NIGHT on a blue strip, large clay-orange CLAY with a cream keyline and three stars underneath. Preserve the lean and proportions. At widths below 170 CSS px, pair the number plate with a plain title.
- [Palmetto illustration](assets/brand/palmetto.png) — The camera faces the oncoming car, so the infield appears on the viewer’s right. The nose points toward the inside tires while the tail slides out toward the wall. The driver can steer right to catch the slide through a left turn. Keep the bumper, both front tires and 37 visible. Put lettering over the dark sky to the left. Leave the illuminated clay spray behind the car. For a narrow layout, put text above the illustration.
- Use the Ködade Arcade imprint above the title. Reserve stars for the identity so they cannot be mistaken for driver ratings. No. 37 is the featured car in this concept. The runtime HUD should read the actual car number.

| Surface | Files | Use |
| --- | --- | --- |
| Repository | [Header](assets/brand/repo-header.png) | 1600 × 500 at full README width |
| Link preview | [Social image](assets/brand/friday-night-clay-social.png) | 1200 × 630 for large cards |
| Browser | [SVG](assets/brand/favicon.svg) · [16](assets/brand/icon-16.png) · [32](assets/brand/icon-32.png) | Simplified number tile |
| App and home screen | [180](assets/brand/icon-180.png) · [192](assets/brand/icon-192.png) · [512](assets/icons/icon-512.png) · [1024](assets/brand/icon-1024.png) | Opaque square artwork for platform masks |
| Race controls | [HUD textures](assets/icons/hud/) | Oval, checkered flag, lap timer, steering wheel, RPM, setup and replay |
| Menus | [Control textures](assets/icons/controls/) | Play, pause, restart, sound, muted, expand and close |

Godot imports the runtime textures under `res://assets/icons/`. Draw the 48 px white control and HUD SVGs at 24 logical pixels and tint with `self_modulate`. Keep import settings with their source files. The [promotional directory](assets/brand/) has a `.gdignore` so large illustrations and design references stay out of the game. Build the car, track and working instruments in Godot.

## Color and type

| Token | sRGB | Use |
| --- | --- | --- |
| Night | `#081329` | Background, timing plates and dark ink |
| Pit wall | `#132541` | Menu surfaces and secondary panels |
| Steel | `#72839F` | Inactive segments and boundaries |
| Dust | `#B5C1D8` | Secondary text and units |
| Floodlight | `#FFF4DC` | Door number, timing digits and primary type |
| Cobalt | `#1857CF` | Bodywork, number plate and active selection |
| Clay | `#FF762E` | Title, current lap and trim |
| Cool white | `#A7C6FF` | Focus outline, tach segments and ghost |
| Caution | `#FFD051` | Yellow flag and caution label |
| Clear | `#86E5BA` | Personal best and green flag |
| Stop | `#FF8577` | Invalid lap and red flag |

Floodlight text has 16.9∶1 contrast on night and 5.8∶1 on cobalt. Clay on night gives 6.9∶1. Use night text on orange actions and light text on cobalt. Keep the timing plate solid enough to read over floodlights. Pair flags with words and lap differences with a sign.

| Role | Family and fallback | Size / line height |
| --- | --- | --- |
| Track names and section headings | Barlow Condensed 700, sans-serif | 28 / 32 px |
| Speed | Barlow Condensed 800, sans-serif | 64 / 68 px |
| Times, lap count and RPM | Roboto Mono 700, monospace | 24 / 28 px, compact 16 / 20 px |
| Instructions and controls | Barlow 500 or 700, system-ui, sans-serif | 18 / 24 px |
| Arcade imprint | Barlow 700, system-ui, sans-serif | 12 / 16 px with 0.2em tracking |

The title is outlined vector artwork. Use upright tabular figures with space for signs, units and three decimal places. UI fonts are not bundled. Use local fallbacks until the font files and license notices are included. Keep the installed game offline.

Use a 4 px grid, 8 px between values and labels, 16 px of inner padding and 24–32 px safe margins on a 1280 × 720 reference viewport. Put a single angled cut on the inward edge of instrument plates.

## Palmetto Speedway · first playable build

![Design illustration of the chase view with the No. 37 on a left turn, timing in the upper right and a tachometer in the lower right.](assets/brand/hot-laps.png)

**Chase-camera and HUD concept.** The scene is an illustration with example readings. M1 covers solo handling. The timing plate and validated lap counter belong to M2.

### What the driver sees

- **Car** — A low roof, visible cage, narrow sheet-metal nose, tubular bumper, exposed front tires and suspension, broad rear quarters and a short spoiler lip. Let clay accumulate behind the wheels and across the tail. Keep enough blue visible to read yaw against the track.
- **Camera** — Start about 6 m behind and 3 m above the car. Tune for a car spanning roughly one third of the screen. Blend travel direction and chassis heading so countersteering leaves the exit visible. Keep the horizon level and settle behind the car after a spin or reset. Do not force a heading change at low speed.
- **Track** — Run the flat quarter-mile oval counterclockwise. Every turn bends left. From the cockpit or chase camera, keep the infield on the left and the outside wall on the right. Space worn pale tires around the infield, a patched wall and catch fence outside, and a lit scoring booth near the stands. Give turns one and three distinct visual landmarks. Leave the racing line free of floating arrows.
- **Lighting** — Cross-light the ruts with warm reflected clay under cool white poles. Keep dark gaps between pools of light. Limit bloom to the fixtures. Fine dust catches the light behind the car. It should clear before it can hide the next apex.
- **Feedback** — Let engine pitch follow revs, tire scrub follow slip and clay impacts follow surface contact. Scale the spray with wheelspin. Reduced motion turns off camera shake and speed zoom and cuts dust density. Preserve the front-wheel angle, steering response and track visibility.

### Instruments and later race nights

| Milestone | Display | Behavior |
| --- | --- | --- |
| M1 · Solo | Track and session at upper left, speed and tach at lower right | Read speed and RPM from simulation state. Keep the corner exit clear. |
| M2 · Timing | Valid lap, last, best and signed difference | Show seconds to three decimals. Use a dash until a valid result exists. Last minus best gives the displayed difference. Keep the ghost translucent and visibly distinct from traffic. |
| M3 · Traffic | Position and field size | Add position to the session plate. Preserve visibility of cars running alongside. |
| M4 · Race night | Session, flags and transfer position | Label qualifying, heat, B-main and A-main explicitly. Use a small flag with a short text cue. Show finishing order between races. |
| M5 · Surface and setup | Grip cues in the surface and setup values in the pits | Show changes where a driver would notice them. Keep setup controls off the driving view. |
| M6 · Season | Track, payout, repairs and standing | Use a compact printed results sheet with net earnings and points separated. |

A freshly watered groove is dark with a broken sheen. Packed clay has closely spaced tire streaks. The worn slick line reflects longer bands of light. The outside cushion is a raised strip of loose, brighter material. At M5, drive these visual changes from the same lane samples used for grip. Until then, avoid promising track evolution in the interface.

## Web page

1. Center a wide hero up to 1200 px with 32 px gutters. Use the left 40% for the title, a short premise and a single primary action. Keep the door number and open wheels visible on the right.
2. Show development status and a source link until verified desktop builds exist. Offer macOS, Windows and Linux downloads as they become available. A web edition at `clay.kodade.com` depends on measured browser performance.
3. Below 720 px stack the wordmark, artwork and action with 16 px gutters. Avoid repeating the title inside a cropped banner. Keep the car intact.
4. Explain the low line and cushion with a short track illustration. Show supported controls and available sessions separately from the roadmap. Link source, credits and the MIT license.
5. Use semantic controls, 48 × 48 px targets and a 2 px cool-white focus outline with a dark gap. Provide keyboard and controller paths through game menus. Restore focus when dialogs close. Pause on lost focus and resume explicitly.

## Review on track

Check app icons at 16 and 32 px and both printed layouts at thumbnail size. During M1, run twenty consecutive solo laps on Palmetto. Try both grooves, repeat one corner at two throttle settings, catch a slide, spin and reset. Record speed, yaw and slip alongside driver comments. Check keyboard and physical controller separately, with muted audio and reduced motion. Inspect the exit at 1280 × 720 and 1920 × 1080. Record frame pacing on real hardware before adding traffic.
