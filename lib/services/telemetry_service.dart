import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/analysis_result.dart';
import '../observer/alert_observer.dart';
import 'history_service.dart';
import 'optimizer_service.dart';

class TelemetryService {
  final OptimizerService optimizer;
  final HistoryService history;
  final AlertObserver observer;

  TelemetryService({
    required this.optimizer,
    required this.history,
    required this.observer,
  });

  Future<List<AnalysisResult>> processSectorFiles(
    List<String> sectorAssetPaths,
  ) async {
    final tasks = sectorAssetPaths.map(_processSingleSectorFile).toList();

    final resultsByFile = await Future.wait(tasks);

    return resultsByFile.expand((e) => e).toList();
  }

  Future<List<AnalysisResult>> _processSingleSectorFile(String path) async {
    debugPrint('[TELEMETRÍA] Procesando $path...');

    final content = await rootBundle.loadString(path);
    final lines = content.split('\n');

    final results = <AnalysisResult>[];

    for (final rawLine in lines) {
      final line = rawLine.trim();

      if (line.isEmpty) continue;
      if (!line.contains(':')) continue;

      final parts = line.split(':');

      if (parts.length < 2) continue;

      final id = parts[0].trim();

      final values = parts[1]
          .trim()
          .split(RegExp(r'\s+'))
          .where((e) => e.trim().isNotEmpty)
          .map((e) => int.parse(e))
          .toList();

      if (values.isEmpty) continue;
      if (values.any((n) => n <= 0)) continue;

      debugPrint('[TELEMETRÍA] Evaluando $id $values...');

      final result = optimizer.solveWithResult(values, id);

      history.add(result);

      if (result.cost > 12) {
        observer.notify(result.id, result.cost);
      }

      results.add(result);
    }

    debugPrint('[TELEMETRÍA] Finalizado $path');

    return results;
  }
}
