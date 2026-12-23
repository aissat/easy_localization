import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

void main() {
  group('generate -f keys', () {
    late Directory tempDir;

    setUp(() {
      // The generator resolves its paths against the current directory.
      final buildDir = Directory('build')..createSync();
      tempDir = buildDir.createTempSync('generate_test_');
    });

    tearDown(() => tempDir.deleteSync(recursive: true));

    Future<String> generateKeys(
      Map<String, dynamic> translations, [
      List<String> extraArgs = const [],
    ]) async {
      File(path.join(tempDir.path, 'en.json'))
          .writeAsStringSync(jsonEncode(translations));

      final dir = path.split(tempDir.path).join('/');
      final result = await Process.run(
        'dart',
        [
          'bin/generate.dart',
          ...['-f', 'keys', '-S', dir, '-s', 'en.json'],
          ...['-O', dir, '-o', 'keys.g.dart'],
          ...extraArgs,
        ],
        runInShell: Platform.isWindows,
      );
      expect(result.exitCode, 0, reason: '${result.stderr}');

      return File(path.join(tempDir.path, 'keys.g.dart')).readAsStringSync();
    }

    test('writes no doc comments by default', () async {
      final keys = await generateKeys({'title': 'Hello'});

      expect(keys, contains("  static const title = 'title';\n"));
      expect(keys, isNot(contains('///')));
    });

    test('adds the translation above each key', () async {
      final keys = await generateKeys({
        'title': 'Hello {}',
        'profile': {
          'label': 'Reset Password',
        },
      }, [
        '--doc-comments'
      ]);

      expect(keys, contains('''
  /// Hello {}
  static const title = 'title';
  /// Reset Password
  static const profile_label = 'profile.label';
  static const profile = 'profile';
'''));
    });

    test('lists the forms of plural and gender keys', () async {
      final keys = await generateKeys({
        'clicked': {
          'one': 'You clicked {} time!',
          'other': 'You clicked {} times!',
        },
        'gender': {
          'male': 'Hi man',
          'female': 'Hello\ngirl',
          'with_arg': {
            'male': 'Hi man {}',
            'female': 'Hello girl {}',
          },
        },
      }, [
        '-d'
      ]);

      expect(keys, contains('''
  /// - one: You clicked {} time!
  /// - other: You clicked {} times!
  static const clicked = 'clicked';
  /// - male: Hi man {}
  /// - female: Hello girl {}
  static const gender_with_arg = 'gender.with_arg';
  /// - male: Hi man
  /// - female: Hello girl
  static const gender = 'gender';
'''));
    });

    test('keeps every line of a multi-line translation commented', () async {
      final keys = await generateKeys({
        'terms': 'First\n\nSecond\r\nThird\rFourth ',
        'empty': '',
        'count': 3,
      }, [
        '-d'
      ]);

      expect(keys, contains('''
  /// First
  ///
  /// Second
  /// Third
  /// Fourth
  static const terms = 'terms';
  static const empty = 'empty';
  static const count = 'count';
'''));
    });

    test('escapes HTML so that the text shows as it is written', () async {
      final keys = await generateKeys({
        'greeting': 'Hi <name>',
        'entity': 'Use &lt;name&gt; & more',
      }, [
        '-d'
      ]);

      expect(keys, contains(r'''
  /// Hi \<name>
  static const greeting = 'greeting';
  /// Use \&lt;name\&gt; & more
  static const entity = 'entity';
'''));
    });

    test('escapes Markdown so that the text shows as it is written', () async {
      final keys = await generateKeys({
        'inline': r'Save *now* or `[later]` ~ _never_ in C:\dir',
        'untouched': 'snake_case_name, 5 - 3 = 2 #tag {name} @:other_key',
        'blocks': '# Title\n- item\n1. First\n> quote',
        'count': {'one': '*one* day', 'other': '{} *days*'},
      }, [
        '-d'
      ]);

      expect(keys, contains(r'''
  /// Save \*now\* or \`\[later\]\` \~ \_never\_ in C:\\dir
  static const inline = 'inline';
  /// snake_case_name, 5 - 3 = 2 #tag {name} @:other_key
  static const untouched = 'untouched';
  /// \# Title
  /// \- item
  /// 1\. First
  /// \> quote
  static const blocks = 'blocks';
  /// - one: \*one\* day
  /// - other: {} \*days\*
  static const count = 'count';
'''));
    });

    test('works together with --skip-unnecessary-keys', () async {
      final keys = await generateKeys({
        'profile': {'label': 'Reset Password'},
      }, [
        '-d',
        '-u'
      ]);

      expect(keys, contains('''
  /// Reset Password
  static const profile_label = 'profile.label';
'''));
      expect(keys, isNot(contains("static const profile = ")));
    });
  });
}
