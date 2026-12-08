// TEMPORARY: encodes, in ASCII, the analyzer lines that belong to the task
// feature (the runner rewrites non-ASCII characters in annotations).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _b64(String value) => base64Encode(utf8.encode(value));

void main() {
  test('diag: analyzer output', () {
    final ProcessResult result = Process.runSync('dart', <String>[
      'analyze',
      '--no-fatal-infos',
    ]);
    final String output = '${result.stdout}${result.stderr}';
    final List<String> lines = output
        .split('\n')
        .where((String line) => line.contains(' - error - ')
            || line.contains(' - warning - '))
        .where((String line) => line.contains('tasks/') ||
            line.contains('lists/') ||
            line.contains('shell/'))
        .take(25)
        .toList();
    for (final String line in lines) {
      // ignore: avoid_print
      print('::error title=ANA::${_b64(line)}');
    }
  });
}
