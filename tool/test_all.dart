import 'dart:convert';
import 'dart:io';

// -----------------------------------------------------------------------------
// Entry point
// -----------------------------------------------------------------------------

Future<void> main() async {
  print('=== Running all package tests (Offline) ===\n');

  final root = Directory.current;
  print('Root: ${root.path}\n');

  // ---------------------------------------------------------------------------
  // Discover packages
  // ---------------------------------------------------------------------------

  final pubspecFiles = <File>[];

  await for (final entity in root.list(recursive: true, followLinks: false)) {
    if (entity is File && entity.path.endsWith('pubspec.yaml')) {
      pubspecFiles.add(entity);
    }
  }

  if (pubspecFiles.isEmpty) {
    print('No packages found!');
    exit(1);
  }

  pubspecFiles.sort((left, right) => left.path.compareTo(right.path));

  // ---------------------------------------------------------------------------
  // Aggregate counters
  // ---------------------------------------------------------------------------

  int totalPackages = 0;
  int skippedPackages = 0;
  int failedPackages = 0;

  int totalTests = 0;
  int passedTests = 0;
  int skippedTests = 0;
  int failedTests = 0;

  final failedTestRecords = <_FailedTestRecord>[];

  // ---------------------------------------------------------------------------
  // Run tests package by package
  // ---------------------------------------------------------------------------

  for (final file in pubspecFiles) {
    final packageDir = file.parent;
    final testDir = Directory('${packageDir.path}/test');

    if (!testDir.existsSync()) {
      print('Skipping ${packageDir.path} (no test/ folder).');
      skippedPackages++;
      continue;
    }

    final testFiles = testDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('_test.dart'))
        .toList();

    if (testFiles.isEmpty) {
      print('Skipping ${packageDir.path} (no *_test.dart files).');
      skippedPackages++;
      continue;
    }

    print('\n=== ${packageDir.path} ===');

    final summary = await _runPackageTests(packageDir);

    totalPackages++;
    totalTests += summary.totalTests;
    passedTests += summary.passedTests;
    skippedTests += summary.skippedTests;
    failedTests += summary.failedTests;

    for (final failedTestName in summary.failedTestNames) {
      failedTestRecords.add(_FailedTestRecord(packageDir.path, failedTestName));
    }

    if (summary.exitCode != 0) {
      failedPackages++;

      if (summary.totalTests == 0) {
        print('Package failed before reporting test results.');
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Print final summary
  // ---------------------------------------------------------------------------

  print('------------------------------------------------------');
  print(
    'Packages tested: $totalPackages   '
    'Skipped packages: $skippedPackages   '
    'Failed packages: $failedPackages',
  );
  print(
    'Tests total: $totalTests   '
    'Passed: $passedTests   '
    'Skipped: $skippedTests   '
    'Failed: $failedTests',
  );

  if (failedTestRecords.isNotEmpty) {
    print('Failed tests:');

    for (final record in failedTestRecords) {
      print('- ${record.packagePath}: ${record.testName}');
    }
  }

  print('------------------------------------------------------');

  exit(failedPackages == 0 ? 0 : 1);
}

// -----------------------------------------------------------------------------
// Package test runner
// -----------------------------------------------------------------------------

Future<_PackageTestSummary> _runPackageTests(Directory packageDir) async {
  final process = await Process.start(
    'flutter',
    ['test', '--no-pub', '--machine'],
    workingDirectory: packageDir.path,
    runInShell: true,
  );

  // ---------------------------------------------------------------------------
  // Per-package state
  // ---------------------------------------------------------------------------

  final testNamesById = <int, String>{};
  final completedTestIds = <int>{};
  final failedTestNames = <String>[];

  int totalTests = 0;
  int passedTests = 0;
  int skippedTests = 0;
  int failedTests = 0;

  // ---------------------------------------------------------------------------
  // Parse Flutter machine output
  // ---------------------------------------------------------------------------

  final stdoutFuture = process.stdout.transform(utf8.decoder).transform(const LineSplitter()).forEach((line) {
    final event = _tryParseEvent(line);

    if (event == null) {
      return;
    }

    final type = event['type'];

    // -------------------------------------------------------------------------
    // Register test names
    // -------------------------------------------------------------------------

    if (type == 'testStart') {
      final test = event['test'];

      if (test is Map) {
        final testData = test.cast<String, dynamic>();

        if (_shouldIncludeTest(testData)) {
          final testId = testData['id'];
          final name = (testData['name'] ?? '').toString().trim();

          if (testId is int) {
            testNamesById[testId] = name;
          }
        }
      }

      return;
    }

    // -------------------------------------------------------------------------
    // Handle completed tests
    // -------------------------------------------------------------------------

    if (type != 'testDone') {
      return;
    }

    final testId = event['testID'];

    if (testId is! int || completedTestIds.contains(testId)) {
      return;
    }

    final testName = testNamesById[testId];

    if (testName == null) {
      return;
    }

    completedTestIds.add(testId);
    totalTests++;

    final skipped = event['skipped'] == true;
    final result = (event['result'] ?? '').toString();

    if (skipped) {
      skippedTests++;
      print('$testName [SKIP]');
      return;
    }

    if (result == 'success') {
      passedTests++;
      print(testName);
      return;
    }

    failedTests++;
    failedTestNames.add(testName);
    print('$testName [FAIL]');
  });

  // ---------------------------------------------------------------------------
  // Consume stderr to avoid blocking
  // ---------------------------------------------------------------------------

  final stderrFuture = process.stderr.transform(utf8.decoder).transform(const LineSplitter()).forEach((_) {});

  await Future.wait([stdoutFuture, stderrFuture]);

  final exitCode = await process.exitCode;

  return _PackageTestSummary(
    exitCode: exitCode,
    totalTests: totalTests,
    passedTests: passedTests,
    skippedTests: skippedTests,
    failedTests: failedTests,
    failedTestNames: failedTestNames,
  );
}

// -----------------------------------------------------------------------------
// Flutter machine event parsing
// -----------------------------------------------------------------------------

Map<String, dynamic>? _tryParseEvent(String line) {
  try {
    final decoded = jsonDecode(line);

    if (decoded is Map) {
      return decoded.cast<String, dynamic>();
    }
  } catch (_) {
    return null;
  }

  return null;
}

// -----------------------------------------------------------------------------
// Test filtering
// -----------------------------------------------------------------------------

bool _shouldIncludeTest(Map<String, dynamic> testData) {
  final name = (testData['name'] ?? '').toString().trim();

  if (name.isEmpty || name.startsWith('loading ')) {
    return false;
  }

  final url = testData['url'] ?? testData['root_url'];

  return url != null;
}

// -----------------------------------------------------------------------------
// Summary models
// -----------------------------------------------------------------------------

class _PackageTestSummary {
  final int exitCode;
  final int totalTests;
  final int passedTests;
  final int skippedTests;
  final int failedTests;
  final List<String> failedTestNames;

  const _PackageTestSummary({
    required this.exitCode,
    required this.totalTests,
    required this.passedTests,
    required this.skippedTests,
    required this.failedTests,
    required this.failedTestNames,
  });
}

class _FailedTestRecord {
  final String packagePath;
  final String testName;

  const _FailedTestRecord(this.packagePath, this.testName);
}
