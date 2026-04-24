# iPod Classic 2008 — Now Playing Screen Design Spec

## Objective
Achieve 1:1 visual fidelity with the authentic iPod Classic "Now Playing" interface as shown in the reference image. The current implementation has the correct general structure but requires pixel-perfect alignment with the original Apple's design language.

## Reference Analysis

### Screen Layout (320×240 logical, rendered at 2× for sharpness)
The Now Playing screen uses a **two-column layout**:
- **Left column**: Album art (256×256 logical, 512×512 at 2×) with reflection
- **Right column**: Track metadata stacked vertically
- **Bottom**: Progress bar with elapsed/remaining times

### Coordinate System (2× Retina)
All values below are in the 640×480 canvas coordinate space (2×):

#### Top Bar (y: 0–44)
- Background: Linear gradient `#f1f1f1` → `#c8c8c8`
- Bottom border: 1px `#999999`
- "Now Playing" text: 24px bold, `#222222`, positioned at x=26, y=11
- Play indicator (triangle): `#0a84ff` (iOS blue), at x=560, y=15, size ~16px
- Battery icon: `#7ed321` (iOS green), roundRect at x=590, y=12, 36×20 with 3px radius + terminal nub

#### Album Art Section (x: 36, y: 88)
- Album art: 256×256 square
- Reflection: Below art, height 80px, flipped vertically, alpha 0.35
- Reflection fade: Linear gradient mask from `rgba(0,0,0,0.65)` (top) to `rgba(0,0,0,1)` (bottom)
- Placeholder: Light gray `#dddddd` with centered music note glyph

#### Track Metadata (x: 320, right column)
All text uses `-apple-system, "Helvetica Neue", Helvetica, Arial` stack:
- **Title**: Bold 32px, `#000000`, y=96. Clipped to width=280. Marquee scrolls with pause-scroll-pause pattern (1s pause at each end, 40px/sec)
- **Artist**: 26px, `#222222`, y=144
- **Album**: 26px, `#222222`, y=178
- **Star rating**: 28px glyphs, y=216. Filled stars `#000000`, empty stars `#cccccc`, spacing 26px
- **Track count**: 24px, `#333333`, y=258. Format: "{track} of {total}"

#### Progress Bar (x: 174, y: 382)
- Track: width=360, height=26, radius=5
- Track fill: `#f0f0f0`
- Track stroke: `#bbbbbb`, 2px
- Inner highlight: 1px `rgba(0,0,0,0.12)` at top edge
- Progress fill: Linear gradient `#6eb8ff` → `#1a7fd9` (iPod blue)
- Gloss overlay: Linear gradient `rgba(255,255,255,0.45)` → `rgba(255,255,255,0)` on top 45%
- Elapsed time: 26px, `#000000`, x=86, y=376, left-aligned
- Remaining time: 26px, `#000000`, x=602, y=376, right-aligned, prefixed with "-"

### Hardware Body
- Material: Brushed aluminum (silver variant, not graphite)
- Dimensions: 320×520px device, screen bezel 280×213px
- Bezel: Black `#000000` with inset shadow
- Screen: White `#ffffff` background, 3px radius corners
- Click wheel: Off-white `#f5f5f0` with subtle radial gradient
- Center button: Slightly darker `#e8e8e8` with inner shadow
- Wheel labels: `#9a9aa0`, 11px uppercase MENU, 16px prev/next icons

## Current Implementation Gaps

### Critical (Must Fix)
1. **Layout direction**: Change from vertical stack to horizontal two-column
2. **Album art size**: Increase from 100×100 to 256×256 logical
3. **Add reflection**: Mirror effect below album art with gradient fade
4. **Top bar**: Add gradient, "Now Playing" text, blue play icon, green battery
5. **Progress bar styling**: Blue gradient fill with gloss, increase height to 13px logical
6. **Typography scale**: Title 32px, artist/album 26px, times 26px
7. **Add star rating**: 5-star display with filled/empty states
8. **Add track count**: "X of Y" format

### Important (Should Fix)
9. **Marquee behavior**: Change from continuous loop to pause-scroll-pause (1s pause, 40px/sec)
10. **Body material**: Add brushed aluminum texture/gradient
11. **Screen proportions**: Ensure exact 320×240 logical (640×480 at 2×)
12. **Wheel detailing**: Add radial gradient and subtle ring texture

### Polish (Nice to Have)
13. **Accessibility labels**: All interactive elements need aria-labels
14. **Focus states**: Keyboard navigation support for wheel buttons
15. **Color accuracy**: Exact iPod blue/green from Apple's palette

## Elm Implementation Plan

### Model Updates
```elm
type alias Model =
    { currentTime : Float
    , startTime : Float
    , isPlaying : Bool
    , track : Track
    , playbackProgress : Float
    , marqueeEnabled : Bool
    , showLoader : Bool
    , loaderProgress : Float
    , screenOn : Bool
    , rating : Int        -- NEW: 0-5 stars
    , trackNumber : Int   -- NEW: current track
    , totalTracks : Int   -- NEW: total tracks
    }
```

### View Module Restructure
Split into focused functions:
- `viewTopBar`: Gradient bar with title, play icon, battery
- `viewAlbumArt`: Art + reflection group
- `viewTrackInfo`: Title (with marquee), artist, album, stars, track count
- `viewProgressBar`: Track, fill, gloss, time labels
- `viewScreen`: Composes above sections in correct layout

### Marquee.elm Refinement
Change from continuous to pause-scroll-pause:
```elm
-- Cycle: pause 1s → scroll right → pause 1s → scroll left → repeat
-- Speed: 40px/sec
-- Requires tracking phase and accumulated position in Model
```

### New Module: Stars.elm
Pure function: `viewStars : Int -> Svg msg` — renders 5 star glyphs based on rating.

## Accessibility Requirements
- All buttons: `role="button"`, `tabindex="0"`, keyboard handlers
- Screen: `role="img"`, `aria-label="iPod Classic Now Playing screen"`
- Live region for track title when marquee scrolls
- Focus indicators on wheel buttons (outline or glow)

## Verification Checklist
- [ ] Album art is left-aligned, 256×256 logical
- [ ] Reflection appears below art with correct fade
- [ ] "Now Playing" visible in top bar with gradient
- [ ] Play icon is blue (#0a84ff), battery is green (#7ed321)
- [ ] Title is bold 32px, artist/album are 26px
- [ ] Star rating shows 5 stars, filled correctly
- [ ] Progress bar is blue gradient with gloss highlight
- [ ] Times are 26px, positioned at left/right of progress bar
- [ ] Marquee pauses 1s at each end before reversing
- [ ] Body shows brushed aluminum appearance
- [ ] All text uses Helvetica/system font stack
- [ ] repro.sh exits 0
