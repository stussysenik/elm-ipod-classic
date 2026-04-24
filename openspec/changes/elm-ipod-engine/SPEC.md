# Spec: elm-ipod-engine

## Objective
Rebuild the iPod Classic UI as a deterministic, time-scrubbable vector engine. The user defines a point in time and a configuration (marquee on/off, playback state), and the engine renders the exact iPod screen — or exports a sequence of frames as an animated GIF. This is a temporal graphics tool, not an interactive web app. Success means a single-screen, high-fidelity SVG iPod that can be snapshotted or animated with absolute certainty.

## Tech Stack
- **Language:** Elm 0.19.1
- **Renderer:** `elm/svg` (pure data, no CSS animation)
- **Time:** `elm/time` for animation increments
- **Interop:** Elm Ports to a minimal JS shim for GIF encoding (`gif.js` or lighter custom worker)
- **Build:** `elm make` + `elm reactor` for dev
- **Tooling:** `elm-format` for formatting, `repro.sh` as the single source of build truth

## Commands
```bash
# Development
elm reactor

# Production build
elm make src/Main.elm --output=dist/elm.js --optimize

# Format
elm-format --yes src/

# Verify (the checkbox)
./repro.sh
```

## Project Structure
```
/
├── elm.json              → Elm dependencies
├── index.html            → Dev host + JS GIF encoder shim
├── repro.sh              → Build + smoke test (must exit 0)
└── src/
    ├── Main.elm          → Program init, subscriptions, port wiring
    ├── Model.elm         → Single source of truth: iPod state + time
    ├── View.elm          → Pure SVG renderer (Model -> Svg Msg)
    ├── Marquee.elm       → Scroll math: Time -> offset (pure)
    ├── Loader.elm        → Animated loader logic (pure)
    └── Export.elm        → Port commands for static SVG string + GIF frame batch
```

## Code Style
- **UI = f(state) is absolute law.** No side effects in view.
- **Single `Model` record.** All state lives in one place. No component-local state.
- **No CSS animations.** All motion is computed by Elm functions and applied as SVG `transform` or `x`/`y` attributes.
- **Atomic functions.** If a function needs a boolean flag, split it.

Example pattern:
```elm
-- GOOD: two pure functions composed
viewScreen : Time -> NowPlaying -> Svg msg
viewScreen t nowPlaying =
    g []
        [ viewBackground
        , viewMarquee t nowPlaying.title
        , viewProgressBar t nowPlaying
        ]

-- GOOD: marquee is pure math
marqueeOffset : Time -> String -> Float
marqueeOffset t text =
    let speed = 30 -- px/sec
    in modBy (textWidth text + 200) (speed * inSeconds t)
```

## Testing Strategy
- **Primary test:** `repro.sh` compiles and runs a headless frame capture (via Node + JSDOM or Puppeteer) to verify that exporting a 1-second GIF produces a valid file.
- **Unit tests:** `elm-test` for marquee math and model updates (if logic grows beyond trivial).
- **Visual regression:** Manual check of `index.html` against reference iPod dimensions (320x240 screen on 54.8mm x 103.5mm body).

## Boundaries
- **Always:** Keep `View` pure. No `Cmd` or `Sub` in view modules. Run `./repro.sh` before declaring a task done.
- **Ask first:** Adding a new Elm package, changing the iPod model dimensions, adding sound playback.
- **Never:** Import React/Vue/Svelte. Use CSS `animation` or `transition`. Mutate model in place.

## Success Criteria
- [ ] `elm make` compiles with zero errors and zero warnings.
- [ ] The SVG iPod Classic is visually recognizable at a glance (screen + click wheel + body proportions).
- [ ] Marquee scrolls long song titles continuously and loops seamlessly.
- [ ] Static Export button triggers a browser download of the current frame as `.svg`.
- [ ] GIF Export generates a valid `.gif` for a user-specified time range (e.g., `00:24` to `00:48`).
- [ ] GIF Export respects a "Marquee: ON/OFF" toggle.
- [ ] `repro.sh` exits 0, confirming the build and a 10-frame test export succeed.

## Decisions
1. **iPod model:** iPod Classic 2008 (120GB revision). Authentic aluminum front, chrome back, Classic proportions.
2. **Loader design:** Apple-style spinning wheel (radial segments, 12-tick spinner).
3. **GIF resolution:** Full device vector rendered at 2x DPI (scalable, sharp at any size).
4. **Data source:** Hardcoded demo track for rapid prototyping: "The Way You Make Me Feel" by Michael Jackson.
