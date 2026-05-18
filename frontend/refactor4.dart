import 'dart:io';

void main() {
  final dir = Directory('lib/view/screens');
  if (!dir.existsSync()) {
    print('Directory not found: lib/view/screens');
    return;
  }
  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));

  for (var file in files) {
    var content = file.readAsStringSync();
    var originalContent = content;

    // Backgrounds
    var bgRegex1 = RegExp(r'const BoxDecoration\(\s*gradient: LinearGradient\(\s*begin: Alignment\.topCenter,\s*end: Alignment\.bottomCenter,\s*stops: \[0\.0, 0\.53, 1\.0\],\s*colors: \[AppColor\.gradientTop, AppColor\.gradientMiddle, AppColor\.gradientBottom\],\s*\),\s*\)');
    content = content.replaceAll(bgRegex1, 'AppTheme.getBackgroundDecoration()');

    var bgRegex2 = RegExp(r'const BoxDecoration\(\s*gradient: LinearGradient\(\s*begin: Alignment\.topCenter,\s*end: Alignment\.bottomCenter,\s*colors: \[AppColor\.gradientTop, AppColor\.gradientMiddle, AppColor\.gradientBottom\],\s*stops: \[0\.0, 0\.53, 1\.0\],\s*\),\s*\)');
    content = content.replaceAll(bgRegex2, 'AppTheme.getBackgroundDecoration()');

    // Primary Buttons - some constraints might differ slightly so let's check
    var primaryBtnRegex = RegExp(r'ElevatedButton\.styleFrom\(\s*backgroundColor: AppColor\.buttonPrimaryColor,\s*padding: const EdgeInsets\.symmetric\(vertical: 16\),\s*shape: RoundedRectangleBorder\(\s*borderRadius: BorderRadius\.circular\(30\),\s*\),\s*\)');
    content = content.replaceAll(primaryBtnRegex, 'AppTheme.getPrimaryButtonStyle()');

    // Secondary Buttons
    var secondaryBtnRegex = RegExp(r'ElevatedButton\.styleFrom\(\s*backgroundColor: Colors\.white,\s*padding: const EdgeInsets\.symmetric\(vertical: 12\),\s*shape: RoundedRectangleBorder\(\s*borderRadius: BorderRadius\.circular\(30\),\s*\),\s*\)');
    content = content.replaceAll(secondaryBtnRegex, 'AppTheme.getSecondaryButtonStyle()');

    // Ensure AppTheme is imported uniformly!
    if (content != originalContent) {
      if (!content.contains("import 'package:flutter_application_1/core/theme/app_theme.dart';")) {
        content = content.replaceFirst("import 'package:flutter/material.dart';", 
          "import 'package:flutter/material.dart';\nimport 'package:flutter_application_1/core/theme/app_theme.dart';");
      }
      file.writeAsStringSync(content);
      print('Updated styles in ${file.path}');
    }
  }
}
