class Result {
  final String id;
  final List<int> original;
  final List<int> finalSeq;
  final int cost;

  Result({
    required this.id,
    required this.original,
    required this.finalSeq,
    required this.cost,
  });
}
