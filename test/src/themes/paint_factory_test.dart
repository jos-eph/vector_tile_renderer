import 'dart:convert';
import 'dart:ui';

import 'package:test/test.dart';
import 'package:vector_tile_renderer/src/model/tile_model.dart';
import 'package:vector_tile_renderer/src/themes/expression/expression.dart';
import 'package:vector_tile_renderer/src/themes/paint_factory.dart';

import '../test_logger.dart';

List<double>? _dashes(String dashJson) => PaintFactory(testLogger)
    .create(
      'line',
      PaintingStyle.stroke,
      'line',
      jsonDecode('{"line-color": "#000000", "line-dasharray": $dashJson}'),
      null,
    )!
    .evaluate(
      EvaluationContext(
        () => {},
        TileFeatureType.linestring,
        testLogger,
        zoom: 13,
        zoomScaleFactor: 1,
        hasImage: (_) => false,
      ),
    )!
    .strokeDashPattern;

void main() {
  test('reads dash lengths from decoded JSON', () {
    expect(_dashes('[3, 1.5]'), [3.0, 1.5]);
  });
  test('ignores a dash array that has a negative or non-numeric entry', () {
    expect(_dashes('[3, -1]'), isNull);
    expect(_dashes('[3, "1"]'), isNull);
    expect(_dashes('[3]'), isNull);
  });
}
