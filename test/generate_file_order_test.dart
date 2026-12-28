import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

import '../bin/generate.dart';

/// Lists its files in the given order, like a file system that does not sort
/// them by name.
class _UnsortedDirectory extends Fake implements Directory {
  _UnsortedDirectory(this.fileNames);

  final List<String> fileNames;

  @override
  Stream<FileSystemEntity> list({
    bool recursive = false,
    bool followLinks = true,
  }) => Stream.fromIterable(fileNames.map(File.new));
}

void main() {
  test('dirContents returns the files sorted by name', () async {
    final files = await dirContents(
      _UnsortedDirectory(['ko.json', 'ar.json', 'en.json']),
    );

    expect(files.map((file) => path.basename(file.path)), [
      'ar.json',
      'en.json',
      'ko.json',
    ]);
  });
}
