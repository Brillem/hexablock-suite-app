import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// Testing API that reads the imports of every Dart file in one layer of
/// `lib/` and checks them against the Clean Architecture dependency rule.
final class DependencyRuleTestApi {
  late String _layer;
  final List<String> _violations = <String>[];

  void givenTheLayer(String layer) => _layer = layer;

  void whenItsImportsAreRead({required List<String> forbiddenLayers}) {
    final files = Directory(p.join('lib', _layer))
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    for (final file in files) {
      for (final line in file.readAsLinesSync()) {
        final target = _importedLibPath(file.path, line);
        if (target == null) continue;
        final layer = p.split(target).first;
        if (forbiddenLayers.contains(layer)) {
          _violations.add('${file.path} imports $target');
        }
      }
    }
  }

  void thenNoImportPointsOutward() => expect(_violations, isEmpty);

  /// The `lib/`-relative path an `import`, `export` or `part` directive points
  /// to, with single or double quotes, or null when the line is not a directive
  /// of this package. Directives split across lines before the URI are missed.
  static String? _importedLibPath(String filePath, String line) {
    final match = RegExp(
      r'''^\s*(?:import|export|part(?:\s+of)?)\s+(['"])(.+?)\1''',
    ).firstMatch(line);
    if (match == null) return null;
    final uri = match.group(2)!;
    if (uri.startsWith('package:hexablock_suite/')) {
      return uri.substring('package:hexablock_suite/'.length);
    }
    if (uri.startsWith('package:') || uri.startsWith('dart:')) return null;
    final resolved = p.normalize(p.join(p.dirname(filePath), uri));
    return p.relative(resolved, from: 'lib');
  }
}
