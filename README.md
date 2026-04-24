# iPod Classic 2008 — Elm Vector Engine

A zero-dependency* Elm application that renders a pixel-perfect iPod Classic (6th generation, 2008) using pure SVG. No bitmaps. No CSS frameworks. No runtime dependencies beyond Elm's core platform packages.

\* *Runtime dependencies: only `elm/browser`, `elm/core`, `elm/html`, `elm/svg`, `elm/json`, `elm/time`. Build-time: Node.js + Elm compiler.*

---

## Table of Contents

- [Why This Project Exists](#why-this-project-exists)
  - [Code as Liability](#code-as-liability)
  - [Data-Oriented Programming](#data-oriented-programming)
  - [Functional Reactive Purity](#functional-reactive-purity)
- [How It Works](#how-it-works)
  - [Architecture Overview](#architecture-overview)
  - [The State Machine (Model.elm)](#the-state-machine-modelelm)
  - [The Rendering Pipeline (View.elm)](#the-rendering-pipeline-viewelm)
  - [Animation System](#animation-system)
    - [Marquee Scrolling (Marquee.elm)](#marquee-scrolling-marqueeelm)
    - [Radial Spinner (Loader.elm)](#radial-spinner-loaderelm)
  - [Star Ratings (Stars.elm)](#star-ratings-starselm)
  - [Export System (Export.elm + Ports)](#export-system-exportelm--ports)
  - [The JavaScript Shim (index.html)](#the-javascript-shim-indexhtml)
- [Project Structure](#project-structure)
- [Quick Start](#quick-start)
- [Build System](#build-system)
- [Requirements](#requirements)
- [Known Limitations](#known-limitations)
- [Evolution](#evolution)
- [License](#license)

---

## Why This Project Exists

This project was created as a disciplined exercise in **minimal, pure Elm architecture**. The goal: render a historically significant industrial design — the iPod Classic (6th generation, 2008) — using nothing but SVG vectors and immutable state. No bitmap assets. No CSS frameworks. No runtime dependencies beyond Elm's core platform packages.

The iPod Classic represents one of the most iconic pieces of industrial design in consumer electronics history. Recreating it with code is an exercise in precision, patience, and understanding how complex visual fidelity can emerge from simple geometric primitives when composed correctly.

### Code as Liability

Every line of code is a debt to be minimized, not an asset to be grown. The entire application fits in ~7 Elm modules totaling under 1,500 lines. If a feature cannot be expressed in a few pure functions, it is out of scope.

This philosophy directly influenced every architectural decision:
- No bundler (Webpack, Vite, Parcel) — unnecessary for a single-file Elm output
- No CSS animations — all motion is driven by Elm's `Time.every` and explicit frame state
- No external UI libraries — the entire interface is hand-coded SVG

### Data-Oriented Programming

The iPod is not an object. It is a record of floats, strings, and union types. The `Model` in `Model.elm` is the single source of truth. `view` is a pure function from that data to SVG nodes.

This separation means:
- The rendering logic knows nothing about time or animation — it only knows the current state
- State transitions know nothing about SVG — they only manipulate data
- Both are independently testable without a browser environment

### Functional Reactive Purity

State transitions happen only in `update`. Side effects (downloads, GIF encoding) are pushed to the absolute edge via Elm ports. The Elm core remains 100% testable without a browser.

This is the classic Elm architecture pattern:
```
User Event -> update -> new Model -> view -> SVG DOM
```

---

## How It Works

### Architecture Overview

The application follows the standard Elm Architecture (TEA) pattern with three core functions:

```
init       : () -> (Model, Cmd Msg)       -- Start the app with default state
update     : Msg -> Model -> (Model, Cmd Msg)  -- Handle events, return new state
view       : Model -> Html Msg            -- Render the current state as SVG
subscriptions : Model -> Sub Msg          -- Listen to time ticks for animation
```

**Data flow diagram:**
```
Browser Event (click, time tick)
    |
    v
Msg (union type discriminating all possible events)
    |
    v
update : Msg -> Model -> (Model, Cmd Msg)
    |
    +---> New Model (immutable replacement)
    |         |
    |         v
    |     view : Model -> Html Msg
    |         |
    |         v
    |     SVG DOM (rendered by browser)
    |
    +---> Cmd Msg (side effects: ports, HTTP, etc.)
              |
              v
          JavaScript shim (index.html)
```

### The State Machine (Model.elm)

`Model.elm` defines the single source of truth for the entire application state:

```elm
type alias Model =
    { currentTime      : Float   -- seconds since program start (for animation phases)
    , startTime        : Float   -- Unix timestamp when app started
    , isPlaying        : Bool    -- playback state
    , track            : Track   -- current song metadata
    , playbackProgress : Float   -- 0.0 to 1.0
    , marqueeEnabled   : Bool    -- toggle scrolling text
    , showLoader       : Bool    -- show spinner overlay
    , loaderProgress   : Float   -- 0.0 to 1.0
    , screenOn         : Bool    -- screen power state
    , rating           : Int     -- 0 to 5 stars
    , trackNumber      : Int     -- current track index
    , totalTracks      : Int     -- total tracks in playlist
    }
```

**Why this shape?**

Every field answers a specific question the view needs to ask:
- `currentTime` — "What animation phase are we in?" (marquee offset, spinner rotation)
- `playbackProgress` — "How full should the progress bar be?"
- `isPlaying` — "Should we show the play or pause icon?"
- `marqueeEnabled` — "Should the title scroll or stay static?"

The state is intentionally flat. There are no nested objects or opaque class instances. This makes debugging trivial: at any moment, the entire application state is one record you can print.

**How state changes:**

The `update` function in `Main.elm` handles all state transitions:

```elm
update msg model =
    case msg of
        Tick posix ->
            -- Compute delta time and advance playback progress
            let
                t = Time.posixToMillis posix |> toFloat |> (\ms -> ms / 1000)
                newCurrentTime = Basics.max 0 (t - model.startTime)
                deltaTime = newCurrentTime - model.currentTime
                newProgress =
                    if model.isPlaying then
                        Basics.min 1 (model.playbackProgress + deltaTime / model.track.duration)
                    else
                        model.playbackProgress
            in
            ( { model | currentTime = newCurrentTime, playbackProgress = newProgress }
            , Cmd.none
            )

        TogglePlay ->
            ( { model | isPlaying = not model.isPlaying }, Cmd.none )

        ToggleMarquee ->
            ( { model | marqueeEnabled = not model.marqueeEnabled }, Cmd.none )
```

Notice that `update` is a **pure function**: given the same `msg` and `model`, it always returns the same result. No hidden state. No side effects. This is what makes Elm applications predictable and testable.

### The Rendering Pipeline (View.elm)

`View.elm` is the heart of the visual fidelity. It contains no logic about animation timing — it only knows how to turn a `Model` into SVG nodes.

**Coordinate system:**

The SVG uses a fixed `viewBox="0 0 420 720"` with `preserveAspectRatio="xMidYMid meet"`. This means the internal coordinate system is always 420×720 units, and the browser scales it to fit the container while maintaining aspect ratio.

**Layering strategy (bottom to top):**

1. **Definitions (`viewDefs`)** — All gradients, clip paths, and reusable filters are defined once in `<defs>`:
   - `bodySheen` — Diagonal white gradient for the metallic aluminum casing
   - `bodyVignette` — Vertical darkening gradient for depth
   - `screenSurround` — Gray gradient for the screen bezel
   - `glassOverlay` — Subtle reflection on the LCD glass
   - `wheelGradient` — Off-white gradient for the click wheel
   - `progressGradient` — Blue gradient for the playback progress bar

2. **Body Shadow (`viewBodyShadow`)** — Two blurred rectangles beneath the main body create realistic drop shadow

3. **Body (`viewBody`)** — The aluminum shell is built from layered rectangles:
   - Base gray rectangle with rounded corners
   - Diagonal sheen overlay
   - Vertical vignette overlay
   - Bottom radial shadow
   - Top-left highlight arc
   - Bottom fade
   - Inner rim light stroke

   This layering is what creates the "metallic" look without any bitmap textures.

4. **Screen Surround (`viewScreenSurround`)** — The bezel around the LCD:
   - Outer gray gradient rectangle
   - Inner shadow overlay
   - Screen content (clipped to rounded rectangle)
   - Glass reflection overlays
   - Top-left highlight arc

5. **Screen Content (`viewScreen`)** — Everything inside the LCD:
   - Light gray background
   - Status bar with gradient, play/pause indicator, "Now Playing" text, battery icon
   - Album art placeholder with music note
   - Reflection gradient beneath art
   - Metadata: title (with optional marquee), artist, album
   - Star rating
   - Track counter
   - Progress bar with blue fill and white gloss overlay
   - Elapsed and remaining time

6. **Click Wheel (`viewClickWheel`)** — The iconic circular control:
   - Outer shadow glow
   - Wheel surface with gradient
   - Radial highlight
   - MENU label, prev/next icons, play/pause icon
   - Center button with gradient and highlight

**Why SVG over Canvas?**

- SVG is resolution-independent — it looks sharp at any zoom level
- SVG is declarative — the DOM structure mirrors the code structure, making debugging easier
- SVG supports CSS-like styling (gradients, filters) but with precise coordinate control
- SVG can be serialized to a string for export (critical for the download feature)

### Animation System

All animation is driven by `Time.every 16` (~60fps) in `subscriptions`. There are no CSS animations, no `requestAnimationFrame` in JavaScript, no transition libraries.

#### Marquee Scrolling (Marquee.elm)

The marquee implements a **pause-scroll-pause** pattern:

```
Pause 1s -> Scroll right at 40px/s -> Pause 1s -> Snap back -> Repeat
```

`Marquee.offset` is a pure function:
```elm
offset : Float -> Float -> Float -> Float
offset t textWidth clipWidth =
    -- t = elapsed time in seconds
    -- textWidth = rendered width of the text in pixels
    -- clipWidth = visible width of the container in pixels
```

**Why pure?** The function takes time as an argument rather than reading it from a global clock. This means:
- You can test it with any time value: `offset 0.5 300 200` should always return `0` (still in pause phase)
- You can render the iPod at any point in time by passing a different `currentTime`
- The marquee is deterministic and reproducible

#### Radial Spinner (Loader.elm)

The loader is an Apple-style 12-tick radial spinner. Each tick is a `line` element rotated around the center. Brightness is calculated based on distance from the "active" tick:

```elm
alpha = 1.0 - (toFloat distance / toFloat (ticks // 2))
```

The active tick advances based on `floor (t * 12) |> modBy ticks`, giving exactly 12 discrete steps per second.

**Why 12 ticks?** This matches the classic macOS/iOS loading spinner. The eye perceives a continuous rotation because the persistence of vision fills in the gaps between discrete steps.

### Star Ratings (Stars.elm)

Renders a 5-star rating using Unicode star characters (`★`). This is a deliberate choice:

- No external icon fonts or SVG icon sets needed
- Unicode stars scale perfectly with `fontSize`
- Color can be changed per-star by setting `fill` on each `text_` node

```elm
view : Int -> Float -> Float -> Svg msg
view rating x_ y_ =
    let
        clamped = clamp 0 5 rating
        starView idx =
            let
                color = if idx < clamped then filledColor else emptyColor
            in
            text_ [ ... ] [ text "\u{2605}" ]
    in
    g [] (List.range 0 4 |> List.map starView)
```

### Export System (Export.elm + Ports)

Elm is sandboxed — it cannot directly access the DOM or trigger file downloads. Export is handled through **ports**, which are the only bridge between Elm and JavaScript.

`Export.elm` defines two ports:

```elm
port requestSvgString : () -> Cmd msg
port requestGifFrames : { startTime : Float, endTime : Float, fps : Int } -> Cmd msg
port svgStringReceived : (String -> msg) -> Sub msg
```

**Why ports?**

- DOM serialization (`XMLSerializer`) is a browser API unavailable in Elm
- GIF encoding (`gif.js`) is a JavaScript library
- File downloads (`Blob`, `URL.createObjectURL`) require browser APIs

By pushing these concerns to JavaScript, the Elm core stays 100% pure. The JavaScript shim (in `index.html`) is only 100 lines and has a single responsibility: bridge Elm's port commands to browser APIs.

**SVG Export flow:**
```
User clicks "Export SVG"
    |
    v
Elm sends `requestSvgString ()` through port
    |
    v
JavaScript receives command, runs `XMLSerializer.serializeToString(svg)`
    |
    v
Creates Blob, generates object URL, triggers `<a download>` click
    |
    v
Sends SVG string back to Elm via `svgStringReceived` subscription
```

**GIF Export flow:**
```
User clicks "Export GIF (2s)"
    |
    v
Elm sends `requestGifFrames { startTime=0, endTime=2, fps=12 }`
    |
    v
JavaScript sets up canvas (2x scale for sharp output)
    |
    v
Captures frames by serializing SVG -> Image -> Canvas -> ImageData
    |
    v
If gif.js loaded: encodes all frames into animated GIF (2 workers)
    |
    v
If gif.js failed: downloads each frame as individual PNG
```

### The JavaScript Shim (index.html)

The HTML file has three responsibilities:

1. **Host the Elm runtime** — loads `dist/elm.js` and calls `Elm.Main.init()`
2. **Port bridge** — subscribes to `requestSvgString` and `requestGifFrames` ports
3. **CDN loader** — loads `gif.js` from CDN with fallback handling

**Why no build step for HTML?** The HTML is simple enough to be hand-written. Adding a build pipeline for one static file would be over-engineering.

**Why CDN for gif.js?** `gif.js` is a large library (~50KB) used only for the export feature. Loading it from CDN means:
- It's not in `node_modules` (keeping install small)
- Users who never export GIFs don't download it
- If the CDN fails, the app degrades gracefully to PNG frame export

---

## Project Structure

```
├── elm.json               # Elm package manifest (canonical dependency list)
├── index.html             # Host page + JavaScript port shim
├── package.json           # Node toolchain (elm compiler via npm)
├── package-lock.json      # Locked dependency versions
├── repro.sh               # Verified build script (exit 0 = artifact OK)
├── .gitignore             # Excludes build artifacts and node_modules
├── openspec/              # OpenSpec change tracking (optional)
│   ├── config.yaml
│   └── changes/
│       └── elm-ipod-engine/
│           ├── DESIGN.md
│           └── SPEC.md
├── .claude/               # Claude IDE commands and skills
├── .opencode/             # Opencode IDE commands and skills
└── src/
    ├── Main.elm           # Entry point: init, update, subscriptions
    ├── Model.elm          # State shape + pure data definitions
    ├── View.elm           # SVG rendering (body, screen, click wheel)
    ├── Marquee.elm        # Scrolling text animation logic
    ├── Stars.elm          # Star rating renderer
    ├── Loader.elm         # Async data loading spinner
    └── Export.elm         # Port commands for SVG/GIF export
```

**Module responsibilities:**

| Module | Lines | Purpose |
|--------|-------|---------|
| `Main.elm` | ~143 | Wiring: program initialization, message routing, subscriptions |
| `Model.elm` | ~59 | Data schema: the canonical shape of all application state |
| `View.elm` | ~980 | Rendering: every SVG element that appears on screen |
| `Marquee.elm` | ~49 | Animation: pure function computing scroll offset from time |
| `Stars.elm` | ~58 | Component: 5-star rating with Unicode characters |
| `Loader.elm` | ~61 | Animation: radial spinner with 12 discrete ticks |
| `Export.elm` | ~28 | Ports: type-safe bridge to JavaScript for file export |

---

## Quick Start

```bash
# 1. Install Elm compiler (via npm)
npm install

# 2. Build optimized JS output
npx elm make src/Main.elm --output=dist/elm.js --optimize

# Or use the validated build script:
chmod +x repro.sh
./repro.sh

# 3. Serve index.html (any static server works)
npx serve .          # or: python3 -m http.server 8000
```

Open `http://localhost:3000` (or `8000`) and the iPod renders in `#app`.

**Interactive controls:**
- **Play/Pause** — toggles playback state and progress bar animation
- **Marquee On/Off** — toggles title scrolling
- **Export SVG** — downloads the current frame as a vector SVG file
- **Export GIF (2s)** — captures a 2-second, 12fps animation as GIF (or PNG frames if CDN unavailable)

---

## Build System

```
src/*.elm  ──►  elm make --optimize  ──►  dist/elm.js  ──►  index.html (loads)
                                      ──►  repro.sh validates
```

- **No bundler:** Webpack, Vite, and Parcel are unnecessary. Elm's compiler outputs a single self-contained JS file.
- **No transpiler:** Elm compiles directly to ES5-compatible JavaScript.
- **Verified builds:** `repro.sh` is the binary truth. It compiles, checks artifact size (> 1KB), and exits `0` only when the build is healthy.

**Build commands:**

```bash
# Development build (fast, unoptimized)
npx elm make src/Main.elm --output=dist/elm.js

# Production build (optimized + minified)
npx elm make src/Main.elm --output=dist/elm.js --optimize

# Format source
npx elm-format src/ --yes

# Verify build integrity
./repro.sh   # idempotent; validates artifact size > 1KB
```

---

## Requirements

- **Node.js** ≥ 18 (for npm/npx)
- **Elm** 0.19.1 (installed automatically via `npm install`)
- A modern browser with SVG support

---

## Known Limitations

1. **GIF time accuracy:** Frame capture snapshots the current SVG DOM. For frame-perfect animation GIFs, the engine would need to re-render at explicit time steps rather than capturing the live DOM.
2. **No tests yet:** `elm-test` is the intended path. The pure `update`/`view` split makes property-based testing straightforward.
3. **Single viewport size:** The SVG scales via CSS, but the internal coordinate system is fixed. True responsive rendering would require dynamic `viewBox` calculations.

---

## Evolution

- **v0:** Static SVG iPod chassis
- **v0.1:** Added marquee scrolling for track titles
- **v0.2:** Added starfield background effect (removed in favor of clean design)
- **v0.3:** Added SVG and GIF export via ports
- **v0.4:** Added OpenSpec change tracking, IDE skills, and comprehensive documentation
- **Current:** Verified build pipeline (`repro.sh`), documented architecture, private GitHub repository

---

## License

ISC

---

*Industrial design reference: Apple iPod Classic (6th generation), 2008.*
*No proprietary assets are included. All geometry is reverse-engineered from public product photography and measurements.*
