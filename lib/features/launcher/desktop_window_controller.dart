import 'dart:io';

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

class DesktopWindowController {
  static bool get _desktop =>
      !kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux);

  static Future<void> initialize() async {
    await windowManager.ensureInitialized();
    await windowManager.waitUntilReadyToShow(
      const WindowOptions(
        size: Size(620, 740),
        minimumSize: Size(360, 500),
        center: true,
        title: 'iDictation',
        titleBarStyle: TitleBarStyle.hidden,
        backgroundColor: Colors.transparent,
      ),
      () async {
        await windowManager.setResizable(true);
        await windowManager.setPreventClose(false);
        await windowManager.show();
        await windowManager.focus();
      },
    );
  }

  static Future<void> minimizeToBadge() async {
    if (_desktop) await windowManager.minimize();
  }

  static Future<void> close() async {
    if (_desktop) await windowManager.close();
  }
}
