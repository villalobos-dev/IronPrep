import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Colours and fonts live in lib/core/theme. Everything else reads them from
/// there, so the app keeps one look. See AGENTS.md.
final _rules = {
  RegExp(r'\bColor(\.from\w+)?\('): 'use the colorScheme or AppColors',
  RegExp(r'\b(Cupertino)?Colors\.(?!transparent\b)'):
      'use the colorScheme or AppColors',
  RegExp(r'\b(fontFamily|fontSize)\s*:'): 'use the textTheme',
};

List<String> _problems(String line) {
  if (line.trimLeft().startsWith('//')) return const [];
  return [
    for (final MapEntry(key: pattern, value: advice) in _rules.entries)
      if (pattern.hasMatch(line)) advice,
  ];
}

void main() {
  test('no file outside core/theme sets its own colour or font', () {
    final found = <String>[];

    for (final file in Directory('lib').listSync(recursive: true)) {
      final path = file.path.replaceAll(r'\', '/');
      if (file is! File ||
          !path.endsWith('.dart') ||
          path.endsWith('.g.dart') ||
          path.startsWith('lib/core/theme/') ||
          path == 'lib/theme_demo.dart') {
        continue;
      }
      for (final (index, line) in file.readAsLinesSync().indexed) {
        for (final advice in _problems(line)) {
          found.add('$path:${index + 1}: $advice\n    ${line.trim()}');
        }
      }
    }

    expect(found, isEmpty, reason: found.join('\n'));
  });

  test('the check finds direct colours and fonts, and allows shared ones', () {
    for (final bad in [
      'color: Color(0xFF00FF00),',
      'color: const Color.fromARGB(255, 0, 0, 0),',
      'color: Colors.red,',
      'style: TextStyle(fontSize: 18),',
      "style: TextStyle(fontFamily: 'Roboto'),",
    ]) {
      expect(_problems(bad), isNotEmpty, reason: bad);
    }

    for (final good in [
      'color: AppColors.fresh,',
      'color: Theme.of(context).colorScheme.primary,',
      'color: Colors.transparent,',
      'final Color? accent;',
      '// Never write Colors.red here.',
    ]) {
      expect(_problems(good), isEmpty, reason: good);
    }
  });
}
