import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kangoos_app/capture/capture_settings_repository.dart';
import 'package:kangoos_app/tray/native_tray_icon.dart';
import 'package:kangoos_app/tray/tray_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const windowChannel = MethodChannel('window_manager');
  const kangoosWindowChannel = MethodChannel('kangoos/window');
  final windowCalls = <String>[];

  setUp(() {
    windowCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(windowChannel, (call) async {
      windowCalls.add(call.method);
      if (call.method == 'isFullScreen' ||
          call.method == 'isMaximized' ||
          call.method == 'isMinimized') {
        return false;
      }
      return null;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(kangoosWindowChannel, (_) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(windowChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(kangoosWindowChannel, null);
  });

  test('initializes native taskbar support before tray window operations',
      () async {
    final tray = _FakeTrayIcon();
    final service = TrayService(
      captureSettingsRepository: CaptureSettingsRepository(),
      createTrayIcon: tray.create,
    );
    addTearDown(service.dispose);

    await service.init();

    expect(
      windowCalls,
      containsAllInOrder([
        'ensureInitialized',
        'waitUntilReadyToShow',
        'setPreventClose',
      ]),
    );
    expect(tray.iconAsset, 'assets/tray_icon.ico');
    expect(tray.tooltip, 'KangoOS');
  }, skip: !Platform.isWindows);

  test('a click on the tray icon brings the main window back', () async {
    final tray = _FakeTrayIcon();
    final service = TrayService(
      captureSettingsRepository: CaptureSettingsRepository(),
      createTrayIcon: tray.create,
    );
    addTearDown(service.dispose);
    await service.init();
    windowCalls.clear();

    tray.onClick!();
    await pumpEventQueue();

    expect(windowCalls, containsAllInOrder(['show', 'focus']));
  }, skip: !Platform.isWindows);

  test('a right click on the tray icon opens the panel', () async {
    final tray = _FakeTrayIcon();
    final service = TrayService(
      captureSettingsRepository: CaptureSettingsRepository(),
      createTrayIcon: tray.create,
    );
    addTearDown(service.dispose);
    await service.init();
    windowCalls.clear();

    tray.onRightClick!();
    await pumpEventQueue();

    expect(
      windowCalls,
      containsAllInOrder(['hide', 'setSkipTaskbar', 'setAlwaysOnTop', 'show']),
    );
    expect(service.panelVisible.value, isTrue);
  }, skip: !Platform.isWindows);

  test('disposing the service removes the tray icon', () async {
    final tray = _FakeTrayIcon();
    final service = TrayService(
      captureSettingsRepository: CaptureSettingsRepository(),
      createTrayIcon: tray.create,
    );
    await service.init();

    service.dispose();

    expect(tray.disposed, isTrue);
  }, skip: !Platform.isWindows);
}

class _FakeTrayIcon implements AppTrayIcon {
  String? iconAsset;
  String? tooltip;
  void Function()? onClick;
  void Function()? onRightClick;
  var disposed = false;

  AppTrayIcon create({
    required String iconAsset,
    required String tooltip,
    required void Function() onClick,
    required void Function() onRightClick,
  }) {
    this.iconAsset = iconAsset;
    this.tooltip = tooltip;
    this.onClick = onClick;
    this.onRightClick = onRightClick;
    return this;
  }

  @override
  void dispose() => disposed = true;
}
