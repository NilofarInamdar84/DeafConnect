import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint, debugPrintStack;
import 'package:flutter/services.dart' show rootBundle;

class PredictionServiceException implements Exception {
  const PredictionServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SignPrediction {
  const SignPrediction({
    required this.label,
    required this.confidence,
    required this.margin,
  });

  final String label;
  final double confidence;
  final double margin;
}

class PredictionService {
  static Future<_ForestModel>? _modelFuture;

  static Future<SignPrediction> predict(List<double> features) async {
    if (features.length != 63) {
      throw PredictionServiceException(
        'Sign recognition received ${features.length} features; expected 63.',
      );
    }
    if (features.any((feature) => !feature.isFinite)) {
      throw const PredictionServiceException(
        'Sign recognition received invalid landmark values.',
      );
    }

    final model = await (_modelFuture ??= _ForestModel.load());
    return model.predict(features);
  }
}

class _ForestModel {
  const _ForestModel({required this.classes, required this.trees});

  final List<String> classes;
  final List<_DecisionTree> trees;

  static Future<_ForestModel> load() async {
    try {
      final json = await rootBundle.loadString('assets/sign_model.json');
      final decoded = jsonDecode(json);
      if (decoded is! Map<String, dynamic> ||
          decoded['version'] != 1 ||
          decoded['classes'] is! List ||
          decoded['trees'] is! List) {
        throw const FormatException('Unsupported sign model format.');
      }

      final classValues = (decoded['classes'] as List).cast<Object?>();
      if (classValues.length < 2 ||
          classValues.any((value) => value is! String)) {
        throw const FormatException('The sign model has invalid classes.');
      }
      final classes = classValues.cast<String>();

      final treeValues = (decoded['trees'] as List).cast<Object?>();
      if (treeValues.isEmpty) {
        throw const FormatException('The sign model contains no trees.');
      }
      final trees = treeValues
          .map(_DecisionTree.fromJson)
          .toList(growable: false);
      if (trees.any(
        (tree) => tree.leafProbabilities.any(
          (probabilities) =>
              probabilities != null && probabilities.length != classes.length,
        ),
      )) {
        throw const FormatException(
          'The sign model tree classes do not match the model classes.',
        );
      }

      return _ForestModel(classes: classes, trees: trees);
    } catch (error, stackTrace) {
      debugPrint('DeafConnect: Could not load on-device sign model: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw PredictionServiceException(
        'On-device sign recognition model could not be loaded: $error',
      );
    }
  }

  SignPrediction predict(List<double> features) {
    final totals = List<double>.filled(classes.length, 0);

    for (final tree in trees) {
      final probabilities = tree.predict(features);
      for (var classIndex = 0; classIndex < classes.length; classIndex++) {
        totals[classIndex] += probabilities[classIndex];
      }
    }

    var bestIndex = 0;
    var secondBestIndex = 1;
    if (totals[secondBestIndex] > totals[bestIndex]) {
      final previousBest = bestIndex;
      bestIndex = secondBestIndex;
      secondBestIndex = previousBest;
    }
    for (var index = 2; index < totals.length; index++) {
      if (totals[index] > totals[bestIndex]) {
        secondBestIndex = bestIndex;
        bestIndex = index;
      } else if (totals[index] > totals[secondBestIndex]) {
        secondBestIndex = index;
      }
    }

    final confidence = totals[bestIndex] / trees.length;
    return SignPrediction(
      label: classes[bestIndex],
      confidence: confidence,
      margin: (totals[bestIndex] - totals[secondBestIndex]) / trees.length,
    );
  }
}

class _DecisionTree {
  const _DecisionTree({
    required this.features,
    required this.thresholds,
    required this.leftChildren,
    required this.rightChildren,
    required this.leafProbabilities,
  });

  final List<int> features;
  final List<double> thresholds;
  final List<int> leftChildren;
  final List<int> rightChildren;
  final List<List<double>?> leafProbabilities;

  factory _DecisionTree.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('The sign model contains an invalid tree.');
    }

    final features = _integerColumn(value['f'], 'tree features');
    final thresholds = _numberColumn(value['t'], 'tree thresholds');
    final leftChildren = _integerColumn(value['l'], 'left children');
    final rightChildren = _integerColumn(value['r'], 'right children');
    final rawProbabilities = value['p'];
    if (rawProbabilities is! List ||
        features.isEmpty ||
        thresholds.length != features.length ||
        leftChildren.length != features.length ||
        rightChildren.length != features.length ||
        rawProbabilities.length != features.length) {
      throw const FormatException('The sign model tree has invalid nodes.');
    }

    final leafProbabilities = <List<double>?>[];
    for (var index = 0; index < features.length; index++) {
      final raw = rawProbabilities[index];
      if (features[index] < 0) {
        final probabilities = _numberColumn(raw, 'leaf probabilities');
        if (probabilities.isEmpty) {
          throw const FormatException('A sign model leaf has no classes.');
        }
        leafProbabilities.add(probabilities);
      } else {
        if (features[index] >= 63 ||
            leftChildren[index] < 0 ||
            leftChildren[index] >= features.length ||
            rightChildren[index] < 0 ||
            rightChildren[index] >= features.length ||
            raw != null) {
          throw const FormatException(
            'The sign model contains an invalid node.',
          );
        }
        leafProbabilities.add(null);
      }
    }

    return _DecisionTree(
      features: features,
      thresholds: thresholds,
      leftChildren: leftChildren,
      rightChildren: rightChildren,
      leafProbabilities: leafProbabilities,
    );
  }

  List<double> predict(List<double> input) {
    var node = 0;
    var steps = 0;
    while (features[node] >= 0) {
      if (steps++ >= features.length) {
        throw const PredictionServiceException(
          'The on-device sign model contains a broken tree.',
        );
      }
      final featureIndex = features[node];
      node = input[featureIndex] <= thresholds[node]
          ? leftChildren[node]
          : rightChildren[node];
    }

    return leafProbabilities[node]!;
  }
}

List<int> _integerColumn(Object? value, String name) {
  if (value is! List || value.any((item) => item is! int)) {
    throw FormatException('The sign model has invalid $name.');
  }
  return value.cast<int>();
}

List<double> _numberColumn(Object? value, String name) {
  if (value is! List || value.any((item) => item is! num || !item.isFinite)) {
    throw FormatException('The sign model has invalid $name.');
  }
  return value.cast<num>().map((item) => item.toDouble()).toList();
}
