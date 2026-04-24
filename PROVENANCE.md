# Provenance

## Origin

This project was created as a disciplined exercise in **minimal, pure Elm architecture**. The goal: render a historically significant industrial design — the iPod Classic (6th generation, 2008) — using nothing but SVG vectors and immutable state. No bitmap assets. No CSS frameworks. No runtime dependencies beyond Elm's core platform packages.

---

## Design Philosophy

### 1. Code as Liability
Every line is a debt. The entire application fits in ~7 Elm modules. If a feature cannot be expressed in a few pure functions, it is out of scope.

### 2. Data-Oriented Programming
The iPod is not an object. It is a record of floats, strings, and union types. The `Model` in `Model.elm` is the single source of truth. `view` is a pure function from that data to SVG nodes.

### 3. Functional Reactive Purity
State transitions happen only in `update`. Side effects (downloads, GIF encoding) are pushed to the edge via Elm ports. The core remains 100% testable without a browser.

### 4. Verified Builds
`repro.sh` is the binary truth. It compiles, checks artifact size, and exits `0` only when the build is healthy. This script is the canonical reproduction protocol.

---

## Dependency Rationale

| Package | Role | Why Included |
|---------|------|--------------|
| `elm/browser` | Browser embedding | `Browser.element` for the Elm runtime |
| `elm/core` | Language essentials | `Platform`, `Basics`, `List`, `Maybe`, `Result` |
| `elm/html` | HTML host | Wrapper for the SVG root node |
| `elm/svg` | Vector rendering | Every visual element is an SVG primitive |
| `elm/json` | Port serialization | Encode/decode data crossing the JS boundary |
| `elm/time` | Animation clock | `Time.every` drives marquee and transitions |
| `elm` (npm) | Compiler toolchain | `elm make`, `elm repl` via npx |

---

## Build Pipeline

```
src/*.elm  ──►  elm make --optimize  ──►  dist/elm.js  ──►  index.html (loads)
                                      ──►  repro.sh validates
```

- **No bundler:** Webpack, Vite, and Parcel are unnecessary. Elm's compiler outputs a single self-contained JS file.
- **No transpiler:** Elm compiles directly to ES5-compatible JavaScript.
- **CDN fallback:** `gif.js` is loaded from CDN in `index.html`. If it fails, the app degrades to PNG frame export.

---

## Known Limitations

1. **GIF time accuracy:** Frame capture snapshots the current SVG. For frame-perfect animation GIFs, the engine would need to re-render at explicit time steps rather than capturing the live DOM.
2. **No tests yet:** `elm-test` is the intended path. The pure `update`/`view` split makes property-based testing straightforward.
3. **Single viewport size:** The SVG scales via CSS, but the internal coordinate system is fixed. True responsive rendering would require dynamic viewBox calculations.

---

## Evolution

- **v0:** Static SVG iPod chassis.
- **v0.1:** Added marquee scrolling for track titles.
- **v0.2:** Added starfield background effect.
- **v0.3:** Added SVG and GIF export via ports.
- **Current:** Verified build pipeline (`repro.sh`), documented architecture.

---

## Canonical Paths

| File | Purpose |
|------|---------|
| `elm.json` | Elm package manifest — canonical dependency list |
| `src/Main.elm` | Runtime entry point |
| `src/Model.elm` | State schema — canonical data shape |
| `repro.sh` | Build validation — canonical health check |
| `README.md` | Human-facing quick start |
| `PROVENANCE.md` | This file — architectural rationale |

---

## Attribution

Industrial design reference: Apple iPod Classic (6th generation), 2008.  
No proprietary assets are included. All geometry is reverse-engineered from public product photography and measurements.

---

*Last updated: 2026-04-23*
