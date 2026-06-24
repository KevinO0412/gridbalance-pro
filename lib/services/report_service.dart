import 'dart:io';
import '../services/history_service.dart';

class ReportService {
  final File file = File("reporte_auditoria.txt");

  Future<void> generate(HistoryService history) async {
    final data = history.all();

    final buffer = StringBuffer();

    buffer.writeln("REPORTE GRIDBALANCE PRO");
    buffer.writeln("========================");

    for (var item in data) {
      buffer.writeln(
        "ID: ${item.id} | Seq: ${item.input} | Cost: ${item.cost}",
      );
    }

    await file.writeAsString(buffer.toString());
  }
}
