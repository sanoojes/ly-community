# ly-community

> Modified fork of [fairyglade/ly-community](https://codeberg.org/fairyglade/ly-community) (maintained at [sanoojes/ly-community](https://github.com/sanoojes/ly-community)).
>
> **AI Disclaimer:** The modifications, 16:10 padding script, and newly added Lua animations (`BlackHole.lua`, `Starfield.lua`, `MatrixRain.lua`, `Aurora.lua`) in this fork were generated with AI assistance.

This repository contains Lua & `dur` animation scripts for the [Ly display manager](https://codeberg.org/fairyglade/ly).

## Modifications from Upstream

- **16:10 `.dur` support:** Added `animations/dur/blackhole-smooth-240x75.dur` extending the upstream `240x67` (16:9) black hole movie to `240x75` (exact 16:10 on an `8x16` framebuffer font, e.g. `1920x1200`) with seamless starfield padding so nothing is cut off or leaves hard seams.
- **Responsive `ElemCellAuto.lua`:** Updated coordinate handling to use strict unsigned-integer math, dynamic resize detection, and proportional center-box sizing for any aspect ratio (16:10, 16:9, ultrawide, small TTYs).
- **New responsive Lua animations:** Added procedural animations that automatically scale and center to any `ly.width × ly.height`:
  - `BlackHole.lua` — Gargantua-style accretion disk, photon ring, Doppler shift, and twinkling stars.
  - `Starfield.lua` — 3D warp-speed starfield with depth coloring.
  - `MatrixRain.lua` — True-color cascading rain with fading phosphor trails.
  - `Aurora.lua` — Flowing northern-lights curtains with emerald/teal/violet gradients.

## Original Upstream Credits

All original work and licensing belong to the [fairyglade/ly-community](https://codeberg.org/fairyglade/ly-community) contributors (see [LICENSE](LICENSE)).

## Contributing

The same rules from Ly apply for contributing to this repository, so make sure you [check them](https://codeberg.org/fairyglade/ly/src/branch/master/contributing.md)! (Except of course Zig code style, here no code style is preferred).
