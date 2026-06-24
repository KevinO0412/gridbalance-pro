import '../models/analysis_result.dart';

class HistoryService {
  final List<AnalysisResult> _history = [];

  void add(AnalysisResult result) {
    _history.add(result);
  }

  List<AnalysisResult> top5() {
    final copy = [..._history];
    copy.sort((a, b) => b.cost.compareTo(a.cost));
    return copy.take(5).toList();
  }

  // ✅ IMPORTANTE PARA DASHBOARD Y REPORTES
  List<AnalysisResult> all() => _history;
}
