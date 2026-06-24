import '../models/analysis_result.dart';

class CacheService {
  final Map<String, AnalysisResult> _cache = {};

  AnalysisResult? get(String key) {
    return _cache[key];
  }

  void set(String key, AnalysisResult value) {
    _cache[key] = value;
  }

  bool contains(String key) {
    return _cache.containsKey(key);
  }

  Map<String, AnalysisResult> all() {
    return Map.unmodifiable(_cache);
  }

  int get length => _cache.length;

  void clear() {
    _cache.clear();
  }
}
