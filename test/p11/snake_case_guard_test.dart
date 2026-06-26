import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// P11 #28 hygiene: every entity `fromJson` factory should only consume
/// camelCase keys. The wire format for the public backend is camelCase;
/// snake_case keys belong to the OAuth2 token envelope (AuthSession)
/// which is the one documented exception.
void main() {
  final RegExp snakeCase = RegExp(r"json\['([a-z]+_[a-z_0-9]+)'\]");
  final RegExp camelCase = RegExp(r"json\['([a-z][a-zA-Z0-9]*)'\]");
  final RegExp fromJsonFactory = RegExp(r'factory\s+\w+\.fromJson');

  final Directory features = Directory('lib/features');
  final List<File> entityFiles = features
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (File f) =>
            f.path.endsWith('.dart') &&
            (f.path.contains('/domain/entities/') ||
                f.path.endsWith('/entities/auth_response.dart')),
      )
      .toList();

  List<File> filesWithFromJson() => entityFiles
      .where((File f) => fromJsonFactory.hasMatch(f.readAsStringSync()))
      .toList();

  test('every entity fromJson uses camelCase keys', () {
    final List<String> violations = <String>[];
    for (final File file in filesWithFromJson()) {
      final String content = file.readAsStringSync();
      if (file.path.endsWith('auth_session.dart')) {
        continue;
      }
      final Iterable<RegExpMatch> snake = snakeCase.allMatches(content);
      for (final RegExpMatch m in snake) {
        violations.add('${file.path}: ${m.group(0)}');
      }
    }
    expect(violations, isEmpty,
        reason:
            'Entity parsers should read camelCase JSON keys. snake_case '
            'belongs to the OAuth2 token envelope only (see AuthSession).');
  });

  test('each entity fromJson reads at least one camelCase key', () {
    final List<String> missing = <String>[];
    for (final File file in filesWithFromJson()) {
      if (file.path.endsWith('auth_session.dart')) {
        continue;
      }
      final String content = file.readAsStringSync();
      final Iterable<RegExpMatch> camel = camelCase.allMatches(content);
      if (camel.isEmpty) {
        missing.add(file.path);
      }
    }
    expect(missing, isEmpty,
        reason: 'Each entity should read at least one camelCase JSON key.');
  });

  test('AuthSession is the documented OAuth2 snake_case exception', () {
    final File authSession = File('lib/features/auth/domain/entities/auth_session.dart');
    expect(authSession.existsSync(), isTrue);
    final String content = authSession.readAsStringSync();
    expect(
      content.contains("json['access_token']"),
      isTrue,
      reason: 'OAuth2 token response uses snake_case; this is intentional.',
    );
    expect(
      content.contains("json['refresh_token']"),
      isTrue,
      reason: 'OAuth2 token response uses snake_case; this is intentional.',
    );
  });
}