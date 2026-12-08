// TEMPORARY: prints the analyzer output and the test names that fail, as
// check-run annotations. Delete once read.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('diag: command output', () {
    for (final List<String> command in <List<String>>[
      <String>['dart', 'analyze', '--no-fatal-infos'],
    ]) {
      final ProcessResult result = Process.runSync(
        command.first,
        command.sublist(1),
      );
      final String output = '${result.stdout}${result.stderr}';
      final List<String> lines = output
          .split('\n')
          .where((String line) => line.contains(' - error - ')
              || line.contains(' - warning - ')
              || line.contains('error •'))
          .take(30)
          .toList();
      for (final String line in lines) {
        // ignore: avoid_print
        print('::error title=ANALYZE::${line.replaceAll('\r', ' ')}');
      }
    }
  });
}
