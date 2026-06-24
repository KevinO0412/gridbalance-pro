import 'dart:convert';
import 'dart:io';

import '../models/analysis_result.dart';

class PersistenceService {
  final File file = File("historico_cache.dat");

  Future<void> save(List<AnalysisResult> data) async {
    final jsonData = data
        .map((e) => {"id": e.id, "input": e.input, "cost": e.cost})
        .toList();

    await file.writeAsString(jsonEncode(jsonData));
  }

  Future<List<AnalysisResult>> load() async {
    if (!await file.exists()) return [];

    final content = await file.readAsString();
    final data = jsonDecode(content);

    return (data as List).map((e) {
      return AnalysisResult(
        id: e["id"],
        input: List<int>.from(e["input"]),
        cost: e["cost"],
      );
    }).toList();
  }
}
