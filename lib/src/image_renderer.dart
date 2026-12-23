import 'dart:ui';

import 'constants.dart';
import 'logger.dart';
import 'profiling.dart';
import 'renderer.dart';
import 'symbols/text_painter.dart';
import 'themes/theme.dart';
import 'tile_source.dart';

class ImageRenderer {
  final Logger logger;
  final Theme theme;
  final double scale;

  /// Lays out label text. Pass a caching or counting provider to share text
  /// layout between tiles or to find out whether a tile drew any text.
  final TextPainterProvider painterProvider;

  ImageRenderer({
    required this.theme,
    required this.scale,
    this.painterProvider = const DefaultTextPainterProvider(),
    Logger? logger,
  }) : logger = logger ?? const Logger.noop() {
    assert(scale >= 1 && scale <= 4);
  }

  /// The width and height, in pixels, of the images [render] returns.
  int get imageSize => (scale * tileSize).floor();

  /// renders the given tile to an image
  ///
  ///
  /// [zoomScaleFactor] the 1-dimensional scale at which the tile is being
  ///        rendered. If the tile is being rendered at twice it's normal size
  ///        along the x-axis, the zoomScaleFactor would be 2. 1.0 indicates that
  ///        no scaling is being applied.
  /// [zoom] the current zoom level, which is used to filter theme layers
  ///        via `minzoom` and `maxzoom`. Value if provided must be >= 0 and <= 24
  /// [tile] the tile to render
  Future<Image> render(
    TileSource tile, {
    double zoomScaleFactor = 1.0,
    required double zoom,
  }) {
    return profileAsync('RenderImage', () {
      final picture = record(
        tile,
        zoomScaleFactor: zoomScaleFactor,
        zoom: zoom,
      );
      return picture.toImage(imageSize, imageSize);
    });
  }

  /// Records what [render] draws, without rasterizing it, so a caller can
  /// decide whether the image is worth making. The caller disposes the picture.
  Picture record(
    TileSource tile, {
    double zoomScaleFactor = 1.0,
    required double zoom,
  }) {
    final recorder = PictureRecorder();
    final size = scale * tileSize;
    final rect = Rect.fromLTRB(0, 0, size, size);
    final canvas = Canvas(recorder, rect);
    canvas.clipRect(rect);
    canvas.scale(scale, scale);
    Renderer(
      theme: theme,
      painterProvider: painterProvider,
      logger: logger,
    ).render(
      canvas,
      tile,
      zoomScaleFactor: zoomScaleFactor,
      zoom: zoom,
      rotation: 0.0,
    );
    return recorder.endRecording();
  }
}
