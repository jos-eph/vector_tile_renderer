import 'package:flutter/painting.dart' show TextPainter;
import 'package:test/test.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart';

import 'test_files.dart';
import 'test_logger.dart';
import 'test_theme.dart';
import 'test_tile.dart';

void main() {
  Future<void> assertImageWith(Tile tile, {required double zoom}) async {
    final renderer = ImageRenderer(
      theme: lightTheme(),
      scale: 4,
      logger: testLogger,
    );
    final image = await renderer.render(
      TileSource(tileset: Tileset({'openmaptiles': tile})),
      zoomScaleFactor: 4,
      zoom: zoom,
    );
    final imageBytes = await image.toPng();
    final file = await writeTestFile(imageBytes, 'rendered-tile-zoom$zoom.png');
    final stat = await file.stat();
    expect(image.width, 1024);
    expect(image.height, 1024);
    expect(stat.size, isNonZero);
  }

  test('renders a vector tile', () async {
    final tile = await readTestTile(lightTheme());
    await assertImageWith(tile, zoom: 6);
    await assertImageWith(tile, zoom: 13);
    await assertImageWith(tile, zoom: 15);
    await assertImageWith(tile, zoom: 18);
  });

  test('asks the given provider for every label', () async {
    final provider = _RecordingTextPainterProvider();
    final tile = await readTestTile(lightTheme());
    final renderer = ImageRenderer(
      theme: lightTheme(),
      scale: 1,
      painterProvider: provider,
      logger: testLogger,
    );

    final picture = renderer.record(
      TileSource(tileset: Tileset({'openmaptiles': tile})),
      zoom: 15,
    );
    addTearDown(picture.dispose);

    expect(provider.symbols, isNotEmpty);
  });

  test('records what render draws', () async {
    final tile = await readTestTile(lightTheme());
    final source = TileSource(tileset: Tileset({'openmaptiles': tile}));
    final renderer = ImageRenderer(
      theme: lightTheme(),
      scale: 2,
      logger: testLogger,
    );

    final picture = renderer.record(source, zoom: 15);
    addTearDown(picture.dispose);
    final recorded = await picture.toImage(
      renderer.imageSize,
      renderer.imageSize,
    );
    final rendered = await renderer.render(source, zoom: 15);

    expect(renderer.imageSize, 512);
    expect(await recorded.toPng(), await rendered.toPng());
  });

  test('draws a feature once when two tile layers share a name', () async {
    final theme = ThemeReader(logger: testLogger).read({
      'id': 'theme',
      'version': '1',
      'layers': [
        {
          'id': 'land',
          'type': 'fill',
          'source': 'tiles',
          'source-layer': 'land',
          'paint': {'fill-color': 'rgba(0, 0, 0, 0.5)'},
        },
      ],
    });
    TileDataLayer square(double left) => TileDataLayer(
      name: 'land',
      extent: 256,
      features: [
        TileDataFeature(
          type: TileFeatureType.polygon,
          properties: {},
          geometry: null,
          polygons: [
            TilePolygon([
              TileLine([
                TilePoint(left, 0),
                TilePoint(left + 128, 0),
                TilePoint(left + 128, 256),
                TilePoint(left, 256),
              ]),
            ]),
          ],
        ),
      ],
    );
    final data = TileData(layers: [square(0), square(128)]);

    final image = await ImageRenderer(
      theme: theme,
      scale: 1,
    ).render(TileSource(tileset: Tileset({'tiles': data.toTile()})), zoom: 13);
    final pixels = (await image.toByteData())!;
    int alphaAt(int x, int y) => pixels.getUint8((y * 256 + x) * 4 + 3);

    expect(alphaAt(64, 128), closeTo(128, 1));
    expect(alphaAt(192, 128), closeTo(128, 1));
  });
}

class _RecordingTextPainterProvider extends DefaultTextPainterProvider {
  final List<StyledSymbol> symbols = [];

  @override
  TextPainter provide(StyledSymbol symbol) {
    symbols.add(symbol);
    return super.provide(symbol);
  }
}
