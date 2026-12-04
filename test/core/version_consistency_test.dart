import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:simple_assets/core/constants.dart';

void main() {
  test('设置页显示的版本号与 pubspec 一致', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+[0-9]+\s*$',
      multiLine: true,
    ).firstMatch(pubspec);

    expect(match, isNotNull, reason: 'pubspec.yaml 缺少 version: x.y.z+n');
    expect(AppConstants.appVersion, match!.group(1));
  });
}
