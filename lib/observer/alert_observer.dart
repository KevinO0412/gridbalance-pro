import 'dart:io';
import 'package:flutter/foundation.dart';

class AlertObserver {
  final File file = File("incidentes_criticos.log");

  Future<void> notify(String id, int cost) async {
    final msg = "[CRÍTICO] Subred $id costo: $cost\n";

    debugPrint(msg);

    await file.writeAsString(msg, mode: FileMode.append);
  }
}
