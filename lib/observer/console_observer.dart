import 'package:flutter/foundation.dart';

class ConsoleObserver {
  void call(String msg) {
    debugPrint("[CRÍTICO] $msg");
  }
}
