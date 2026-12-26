# CINEGUIDE

An interactive cinematic video direction and guided-recording mobile app built with Flutter, designed with strict **Cinema Hardware Minimalism** (OLED Black `#08080A`, Matte Charcoal `#121215`, Subtle Graphite `#1C1C21`, Hairline Borders `#2A2A32`, Cinema Amber `#F5A623`, Tally Red `#E53935`, `Space Grotesk` + tabular `JetBrains Mono`).

## Screens & Features

1. **Cinema Deck (`lib/features/explore/`)**
   - Occasion filter strip across **6 filmmaking categories** (*Street & Urban Night*, *Coffee & Food Aesthetics*, *Solo Travel & Landscapes*, *Couples & Portraits*, *Car & Bike Rollers*, *Events & Celebrations*).
   - Featured Template Hero Card with a live-animated `CustomPainter` wireframe trajectory preview.
   - Asymmetric editorial Bento grid of **12 curated multi-shot templates (42 unique shots)**.
   - Searchable, multi-facet **Idea Vault** (`MOVE`, `ANGLE`, `LIGHT`) + tactical **Shot Idea Dice** modal sheet.

2. **Director's Shot Brief & Interactive Blocking Stage (`lib/features/shot_brief/`)**
   - Smooth 2.5D morphing **`[ TOP VIEW | SIDE VIEW ]`** `CustomPainter` blocking blueprint powered by `CubicBezier2D` trajectories, FOV frustum cone, subject gaze sector, and Z-elevation floor profile.
   - Interactive haptic timecode scrubber, Play/Pause, and `0.5x` / `1x` speed toggle.
   - Dual-role **`OPERATOR | SUBJECT`** switcher with numbered execution cards, pre-roll checklist, lighting pro tip, and a live-synced **Timed Action Timeline**.
   - Full-screen 3D-flip **Talent Cue Card** (`FLIP 180°` across-the-table toggle) and multi-shot perforated **Sequence Filmstrip** with completion tracking.

3. **Guided Cinema Viewfinder (`lib/features/camera_hud/`)**
   - Live `camera` preview with seamless **Simulated Optical Stage Fallback Mode** for emulators/desktop/denied permissions.
   - Exhaustive `ViewfinderGuideSpec` `CustomPainter` motion guides across all **10 signature camera movements**.
   - Pure `#000000` letterbox/pillarbox masks (`2.39:1`, `16:9`, `9:16`) and toggleable composition grids (`3x3`, `CROSS`, `PHI`, `OFF`).
   - Fused `sensors_plus` gyroscope/accelerometer horizon leveler with `±1.5°` (and Dutch Tilt target) Cinema Amber lock-in + haptic tick (plus `SIM TILT` trim slider in fallback mode).
   - Optional 3-2-1 countdown reticle, top-edge Cinema Amber recording pacing rail, timed **Subject Cue HUD flashes + haptic pulses**, collapsible **6-preset live `ColorFilter.matrix` LUT dial**, quick-peek reminder drawer, morphing Record/Stop shutter, and in-place **`NEXT ->`** multi-shot switcher.

## Architecture

```text
lib/
├── core/
│   ├── models/     # Dart 3 enums, records, CubicBezier2D, sealed ViewfinderGuideSpec, templates & LUTs
│   ├── routing/    # GoRouter configuration with Curves.easeOutExpo fade/slide transitions
│   └── theme/      # Colors, typography, haptics, motion physics, spacing, dark OLED ThemeData
├── data/           # Offline cinema library (6 occasions, 12 templates, 42 shots, 10 moves, 6 LUTs) & Riverpod 3 providers
├── features/
│   ├── explore/    # Screen 1: Cinema Deck, Bento grid, Idea Vault, Shot Idea Dice
│   ├── shot_brief/ # Screen 2: Interactive Blocking Stage, Dual-Role Switcher, Talent Cue Card, Filmstrip
│   └── camera_hud/ # Screen 3: Viewfinder, sensors, motion guides, pacing rail, LUT dial, peek drawer
└── shared/widgets/ # HairlineContainer, CinemaSpecPill, CinemaTactilePressable, CinemaSegmentedControl, MoodSwatchStrip
```

## Development & Verification

```bash
flutter pub get
flutter analyze
flutter test
```
