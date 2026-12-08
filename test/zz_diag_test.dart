// TEMPORARY probe: writes the analyzer and test-load errors to a file that the
// workflow posts as a pull-request comment (annotations are capped at ten).
import 'dart:io';

void main() {
  final ProcessResult result = Process.runSync('dart', <String>[
    'analyze',
    '--no-fatal-infos',
  ]);
  final String output = '${result.stdout}${result.stderr}';
  final StringBuffer buffer = StringBuffer();
  for (final String line in output.split('\n')) {
    if (line.contains(' - error - ') ||
        line.contains(' - warning - ') ||
        line.contains('Compilation failed')) {
      buffer.writeln(line);
    }
  }
  File('build/diagnostics.txt').writeAsStringSync(buffer.toString());
  // ignore: avoid_print
  print('DIAGNOSTICS ${buffer.length} chars');
}
