import 'package:flutter/foundation.dart';
import 'menu_config.dart';

typedef MenuSelectCallback = void Function(MenuItemModel item);
typedef VoidCb = void Function();

class SideMenuController extends ChangeNotifier {
  bool _open = false;
  bool get isOpen => _open;

  // ✅ start with NO active item (jab tak click na ho)
  String? activeKey;

  MenuSelectCallback? onSelect;
  VoidCb? onLogout;
  VoidCb? onDelete;

  void open() {
    if (_open) return;
    _open = true;
    notifyListeners();
  }

  void close() {
    if (!_open) return;
    _open = false;
    notifyListeners();
  }

  void toggle() => _open ? close() : open();

  // ✅ click pe active set hoga
  void setActive(String? key) {
    activeKey = key;
    notifyListeners();
  }

  // ✅ optional: agar kabhi reset chahiye
  void clearActive() {
    activeKey = null;
    notifyListeners();
  }
}
