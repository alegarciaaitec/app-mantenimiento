import 'package:flutter/foundation.dart';

class DemoSettings extends ChangeNotifier {
  bool _simuladorError = false;

  bool get simuladorError => _simuladorError;

  set simuladorError(bool valor) {
    _simuladorError = valor;
    notifyListeners();
  }
}
