import 'package:vector_tile_renderer/vector_tile_renderer.dart';

import 'light_theme.dart';
import 'test_logger.dart';

/// OSM Liberty, a full style for tests that need one.
Theme lightTheme() => ThemeReader(logger: testLogger).read(lightThemeData());
