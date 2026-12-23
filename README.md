# vector_tile_renderer

A fork of [dart-vector-tile-renderer](https://github.com/greensopinion/dart-vector-tile-renderer)
by David Green, which draws vector map tiles to a Flutter canvas or image.

Upstream is no longer maintained. This fork keeps its 6.x line, the one that
draws with `dart:ui` rather than `flutter_gpu`, working with current Flutter.
It is maintained by [Joseph D. Mirarchi](https://github.com/jos-eph) for
[BusNeighbor](https://bus.dydx.org), a bus tracking app for Philadelphia.

![rendered tile](rendered-tile.png)

## Use

```yaml
dependencies:
  vector_tile_renderer:
    git:
      url: https://github.com/jos-eph/vector_tile_renderer.git
      ref: <full commit SHA>
```

## Scope

Changes here are bug fixes, speed, and small additions to the public API. Out
of scope: publishing to pub.dev, a map widget, and full support for the
MapLibre style specification.

[CHANGELOG.md](CHANGELOG.md) lists what differs from upstream 6.1.1.

## Differences from the MapLibre style specification

Styles written for this renderer depend on these, so they will stay:

* `text-letter-spacing` is in pixels, not ems.
* `line-dasharray` is in pixels, not line widths.
* `text-offset` and `text-padding` are ignored.
* A halo is four blurred shadows. Without a `text-halo-blur`, the blur is the
  halo's width, not 0.
* A street name may run past the end of a short street.

These layer types are not drawn: circle, heatmap, hillshade, and sky.

## Contributors

Many thanks to [the contributors](https://github.com/greensopinion/dart-vector-tile-renderer/graphs/contributors) who helped to improve this library.

## License

Copyright 2021 David Green

Copyright 2026 Joseph D. Mirarchi (changes in this fork)

Redistribution and use in source and binary forms, with or without modification,
are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice,
   this list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice, 
   this list of conditions and the following disclaimer in the documentation
   and/or other materials provided with the distribution.

3. Neither the name of the copyright holder nor the names of its contributors
   may be used to endorse or promote products derived from this software without
   specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY
EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES
OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT
SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED
TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR 
BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, 
STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT
 OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
