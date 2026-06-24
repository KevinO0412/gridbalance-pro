import 'dart:io';

class FileObserver {
  final File file = File('incidentes_criticos.log');

  void call(String msg) {
    file.writeAsStringSync("[CRÍTICO] $msg\n", mode: FileMode.append);
  }
}
