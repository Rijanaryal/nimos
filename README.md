# WORLDOS — Nim Web Prototype

The UI and interactions are authored in Nim. Nim compiles to JavaScript for the browser.

## Requirements
- Nim compiler (install from https://nim-lang.org/install.html)

## Build
Open a terminal in this folder:

```bash
nim js -d:release worldos.nim
```

This generates `worldos.js`.

## Run
Open `index.html` in a browser. If your browser blocks local script loading, use VS Code Live Server or any static local server.

This is an early visual prototype: the knowledge nodes are sample data. The next milestone is adding source-backed node data, links between nodes, and saved exploration paths.
