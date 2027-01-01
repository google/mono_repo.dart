import 'dart:io';

import 'package:mono_repo/src/commands/github/github_yaml.dart';
import 'package:mono_repo/src/root_config.dart';
import 'package:path/path.dart' as path;
import 'package:test/test.dart';
import 'package:test_descriptor/test_descriptor.dart' as d;

void main() {
  group('RootConfig', () {
    d.DirectoryDescriptor package(String name) => d.dir(name, [
      d.file('mono_pkg.yaml', ''),
      d.file('pubspec.yaml', 'name: $name'),
    ]);

    test('skips hidden directories when discovering packages', () async {
      await d.dir('.dart_tool', [package('cached')]).create();
      await d.dir('packages', [
        d.dir('.cache', [package('nested')]),
        package('visible'),
      ]).create();

      final config = RootConfig(rootDirectory: d.sandbox);
      expect(config.map((pkg) => pkg.pubspec.name), ['visible']);
    });

    test('skips hidden package files even without recursion', () async {
      await d.dir('.cache', [d.file('mono_pkg.yaml', '')]).create();
      await package('visible').create();

      final config = RootConfig(rootDirectory: d.sandbox, recursive: false);
      expect(config.single.pubspec.name, 'visible');
    });

    test('allows an explicitly selected hidden root', () async {
      await d.dir('.checkout', [package('visible')]).create();

      final config = RootConfig(
        rootDirectory: path.join(d.sandbox, '.checkout'),
      );
      expect(config.single.pubspec.name, 'visible');
    });

    test('parseActionVersions', () {
      final file = File(path.join('..', defaultGitHubWorkflowFilePath));
      final parsedVersions = RootConfig.parseActionVersions(
        file.readAsStringSync(),
      );

      expect(parsedVersions, isNotEmpty);

      final keys = parsedVersions.keys.toList();
      expect(keys, contains('actions/checkout'));
      expect(keys, contains('dart-lang/setup-dart'));
    });
  });
}
