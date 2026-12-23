import 'package:flutter/painting.dart';
import 'package:test/test.dart';
import 'package:vector_tile_renderer/src/themes/expression/expression.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart';

List<Shadow> _haloOf(
  Map<String, dynamic> paint, {
  double zoom = 14,
  double zoomScaleFactor = 1,
}) {
  final theme = ThemeReader().read({
    'version': 8,
    'sources': {
      'source': {'type': 'vector'},
    },
    'layers': [
      {
        'id': 'names',
        'type': 'symbol',
        'source': 'source',
        'source-layer': 'names',
        'layout': {'text-field': '{name}'},
        'paint': {
          'text-color': '#000000',
          'text-halo-color': '#ffffff',
          'text-halo-width': 2.5,
          ...paint,
        },
      },
    ],
  });
  final layer = theme.layers.single as DefaultLayer;
  return layer.style.textHalo!.evaluate(
    EvaluationContext(
      () => {},
      TileFeatureType.point,
      const Logger.noop(),
      zoom: zoom,
      zoomScaleFactor: zoomScaleFactor,
      hasImage: (_) => false,
    ),
  )!;
}

Set<double> _blurs(List<Shadow> halo) => {
  for (final shadow in halo) shadow.blurRadius,
};

void main() {
  test('a halo is four shadows, each its width away', () {
    expect(_haloOf({}).map((shadow) => shadow.offset), [
      const Offset(-2.5, -2.5),
      const Offset(2.5, 2.5),
      const Offset(2.5, -2.5),
      const Offset(-2.5, 2.5),
    ]);
  });

  test('without text-halo-blur, a halo is blurred by its width', () {
    expect(_blurs(_haloOf({})), {2.5});
  });

  test('text-halo-blur sets the blur and leaves the width alone', () {
    final halo = _haloOf({'text-halo-blur': 1});

    expect(_blurs(halo), {1.0});
    expect(halo.first.offset, const Offset(-2.5, -2.5));
  });

  test('a text-halo-blur of 0 is no blur', () {
    expect(_blurs(_haloOf({'text-halo-blur': 0})), {0.0});
  });

  test('a text-halo-blur equal to the width changes nothing', () {
    expect(_haloOf({'text-halo-blur': 2.5}), _haloOf({}));
  });

  test('text-halo-blur can depend on the zoom', () {
    const paint = {
      'text-halo-blur': [
        'interpolate',
        ['linear'],
        ['zoom'],
        12,
        1,
        16,
        3,
      ],
    };

    expect(_blurs(_haloOf(paint, zoom: 12)), {1.0});
    expect(_blurs(_haloOf(paint, zoom: 14)), {2.0});
  });

  test('the blur shrinks with the text on a tile drawn enlarged', () {
    expect(_blurs(_haloOf({'text-halo-blur': 1}, zoomScaleFactor: 4)), {0.25});
  });
}
