import 'package:tray_manager/tray_manager.dart' as native;

abstract interface class AppTrayIcon {
  void dispose();
}

typedef AppTrayIconFactory =
    AppTrayIcon Function({
      required String iconAsset,
      required String tooltip,
      required void Function() onClick,
      required void Function() onRightClick,
    });

class NativeTrayIcon implements AppTrayIcon {
  NativeTrayIcon._(this._trayIcon, this._icon, this._listenerId);

  static AppTrayIcon create({
    required String iconAsset,
    required String tooltip,
    required void Function() onClick,
    required void Function() onRightClick,
  }) {
    final icon = native.ImageAsset.fromAsset(iconAsset);
    if (icon == null) {
      throw StateError('Unable to load the tray icon "$iconAsset".');
    }
    final trayIcon = native.TrayIcon.create();
    if (trayIcon == null) {
      icon.dispose();
      throw StateError('Unable to create the tray icon.');
    }
    trayIcon
      ..icon = icon
      ..setTooltip(tooltip)
      ..setVisible(true);
    final listenerId = trayIcon.addListener((event) {
      switch (event) {
        case native.TrayIconClickedEvent():
          onClick();
        case native.TrayIconRightClickedEvent():
          onRightClick();
        case native.TrayIconDoubleClickedEvent():
          break;
      }
    });
    return NativeTrayIcon._(trayIcon, icon, listenerId);
  }

  final native.TrayIcon _trayIcon;
  final native.Image _icon;
  final native.ListenerId _listenerId;

  @override
  void dispose() {
    _trayIcon
      ..removeListener(_listenerId)
      ..dispose();
    _icon.dispose();
  }
}
