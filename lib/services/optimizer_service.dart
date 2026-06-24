import 'dart:math' as math;

import '../cache/cache_service.dart';
import '../models/analysis_result.dart';

class OptimizerService {
  final CacheService cache;

  OptimizerService(this.cache);

  final Map<String, _TransformResult> _nodeMemo = {};

  AnalysisResult solveWithResult(List<int> sequence, String id) {
    final stateKey = sequence.join(',');

    final cached = cache.get(stateKey);
    if (cached != null) {
      return AnalysisResult(
        id: id,
        originalSequence: cached.originalSequence,
        balancedSequence: cached.balancedSequence,
        cost: cached.cost,
        operations: cached.operations,
      );
    }

    final result = _solveRecursive(sequence, id);

    cache.set(stateKey, result);

    return result;
  }

  AnalysisResult _solveRecursive(List<int> sequence, String id) {
    if (sequence.isEmpty) {
      return AnalysisResult(
        id: id,
        originalSequence: sequence,
        balancedSequence: const [],
        cost: 0,
        operations: const [],
      );
    }

    final maxValue = sequence.reduce(math.max);

    // Límite razonable para evitar árboles infinitos por *2.
    final targetLimit = math.max(30, maxValue * 4 + 12);

    int bestCost = 1 << 30;
    int bestTarget = sequence.first;
    List<String> bestOperations = [];

    for (int target = 1; target <= targetLimit; target++) {
      final candidate = _evaluateSequenceToTarget(
        sequence: sequence,
        target: target,
        index: 0,
        accumulatedCost: 0,
        currentOperations: [],
        bestKnownCost: bestCost,
      );

      if (candidate.cost < bestCost) {
        bestCost = candidate.cost;
        bestTarget = target;
        bestOperations = candidate.operations;
      }
    }

    return AnalysisResult(
      id: id,
      originalSequence: sequence,
      balancedSequence: List<int>.filled(sequence.length, bestTarget),
      cost: bestCost,
      operations: bestOperations,
    );
  }

  _SequenceEvaluation _evaluateSequenceToTarget({
    required List<int> sequence,
    required int target,
    required int index,
    required int accumulatedCost,
    required List<String> currentOperations,
    required int bestKnownCost,
  }) {
    // Poda algorítmica: si ya igualó o superó la mejor solución, corta.
    if (accumulatedCost >= bestKnownCost) {
      return _SequenceEvaluation.invalid();
    }

    if (index >= sequence.length) {
      return _SequenceEvaluation(
        cost: accumulatedCost,
        operations: currentOperations,
      );
    }

    final currentValue = sequence[index];

    final transform = _minTransform(
      current: currentValue,
      target: target,
    );

    if (!transform.valid) {
      return _SequenceEvaluation.invalid();
    }

    final newCost = accumulatedCost + transform.cost;

    if (newCost >= bestKnownCost) {
      return _SequenceEvaluation.invalid();
    }

    final newOperations = [
      ...currentOperations,
      ...transform.operations.map(
        (op) => 'Subnodo índice $index: $op',
      ),
    ];

    return _evaluateSequenceToTarget(
      sequence: sequence,
      target: target,
      index: index + 1,
      accumulatedCost: newCost,
      currentOperations: newOperations,
      bestKnownCost: bestKnownCost,
    );
  }

  _TransformResult _minTransform({
    required int current,
    required int target,
  }) {
    final memoKey = '$current->$target';

    final memoized = _nodeMemo[memoKey];
    if (memoized != null) {
      return memoized;
    }

    int bestCost = 1 << 30;
    List<String> bestOperations = [];

    final limit = math.max(40, math.max(current, target) * 4 + 12);
    final visitedBestCost = <int, int>{};

    void dfs(
      int value,
      int accumulatedCost,
      List<String> operations,
    ) {
      if (accumulatedCost >= bestCost) {
        return;
      }

      if (value <= 0 || value > limit) {
        return;
      }

      final previousBest = visitedBestCost[value];
      if (previousBest != null && previousBest <= accumulatedCost) {
        return;
      }

      visitedBestCost[value] = accumulatedCost;

      if (value == target) {
        bestCost = accumulatedCost;
        bestOperations = operations;
        return;
      }

      // Operación +3
      dfs(
        value + 3,
        accumulatedCost + 1,
        [
          ...operations,
          '$value -> ${value + 3} usando +3 (costo 1)',
        ],
      );

      // Operación -3
      if (value - 3 > 0) {
        dfs(
          value - 3,
          accumulatedCost + 1,
          [
            ...operations,
            '$value -> ${value - 3} usando -3 (costo 1)',
          ],
        );
      }

      // Operación *2
      dfs(
        value * 2,
        accumulatedCost + 4,
        [
          ...operations,
          '$value -> ${value * 2} usando *2 (costo 4)',
        ],
      );

      // Operación /2
      if (value.isEven) {
        dfs(
          value ~/ 2,
          accumulatedCost + 3,
          [
            ...operations,
            '$value -> ${value ~/ 2} usando /2 (costo 3)',
          ],
        );
      }
    }

    dfs(current, 0, []);

    final result = bestCost >= (1 << 30)
        ? _TransformResult.invalid()
        : _TransformResult(
            cost: bestCost,
            operations: bestOperations,
          );

    _nodeMemo[memoKey] = result;

    return result;
  }
}

class _TransformResult {
  final int cost;
  final List<String> operations;
  final bool valid;

  _TransformResult({
    required this.cost,
    required this.operations,
  }) : valid = true;

  _TransformResult.invalid()
      : cost = 1 << 30,
        operations = const [],
        valid = false;
}

class _SequenceEvaluation {
  final int cost;
  final List<String> operations;
  final bool valid;

  _SequenceEvaluation({
    required this.cost,
    required this.operations,
  }) : valid = true;

  _SequenceEvaluation.invalid()
      : cost = 1 << 30,
        operations = const [],
        valid = false;
}
