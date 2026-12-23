import 'package:test/test.dart';
import '../test_theme.dart';

void main() {
  test('provides a light theme', () {
    final theme = lightTheme();
    expect(theme.id, 'osm-liberty');
    expect(theme.version, '2021-08-22');
    expect(theme.tileSources, <String>{
      'openmaptiles',
      'natural_earth_shaded_relief',
    });
  });
}
