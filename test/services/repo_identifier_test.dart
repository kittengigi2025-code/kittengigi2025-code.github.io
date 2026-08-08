import 'package:flutter_test/flutter_test.dart';
import 'package:thousandgloss/services/repo_identifier.dart';

void main() {
  test('parses a bare owner/repo string', () {
    expect(parseRepoIdentifier('flutter/flutter'), 'flutter/flutter');
  });

  test('parses a full GitHub URL', () {
    expect(
      parseRepoIdentifier('https://github.com/flutter/flutter'),
      'flutter/flutter',
    );
  });

  test('rejects input that is not a repo reference', () {
    expect(parseRepoIdentifier('not a repo'), isNull);
    expect(parseRepoIdentifier('https://example.com/a/b'), isNull);
  });
}
