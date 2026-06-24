class AnalysisResult {
  final String id;
  final List<int> originalSequence;
  final List<int> balancedSequence;
  final int cost;
  final List<String> operations;

  AnalysisResult({
    required this.id,
    List<int>? input,
    List<int>? originalSequence,
    List<int>? balancedSequence,
    required this.cost,
    List<String>? operations,
  })  : originalSequence = originalSequence ?? input ?? const [],
        balancedSequence = balancedSequence ?? originalSequence ?? input ?? const [],
        operations = operations ?? const [];

  // Compatibilidad con código anterior que usa result.input
  List<int> get input => originalSequence;

  bool get isCritical => cost > 12;

  String get originalText => originalSequence.join(' ');
  String get balancedText => balancedSequence.join(' ');

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originalSequence': originalSequence,
      'balancedSequence': balancedSequence,
      'cost': cost,
      'operations': operations,
    };
  }

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      id: json['id'].toString(),
      originalSequence: List<int>.from(json['originalSequence'] ?? []),
      balancedSequence: List<int>.from(json['balancedSequence'] ?? []),
      cost: json['cost'] ?? 0,
      operations: List<String>.from(json['operations'] ?? []),
    );
  }
}
