// TEMPORARY probe: writes the analyzer output to build/diagnostics.txt, which
// the workflow posts as a pull-request comment.
import 'dart:io';

void main() {
  final List<String> commands = <String>['dart', 'analyze'];
  for (final String command in <String>['analyze']) {
    final ProcessResult result = Process.runSync('dart', <String>[command]);
    final String output = '${result.stdout}${result.stderr}';
    final List<String> lines = output
        .split('\n')
        .where((String line) => line.contains(' - error - ')
            || line.contains(' - warning - ')
            || line.contains('issues found')
            || line.contains('No issues'))
        .toList();
    Directory('build').createSync(recursive: true);
    File('build/diagnostics.txt').writeAsStringSync(<String>[
      'CMD ${commands.join(' ')}',
      lines.join('\n'),
      'RAW:',
      output.split('\n').take(40).join('\n'),
    ].join('\n'));
  }
}
