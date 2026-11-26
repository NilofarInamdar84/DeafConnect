import 'dart:math' show sqrt;
import 'dart:async';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:hand_landmarker/hand_landmarker.dart';

class RecognitionResult {
  final String? label;
  final double? confidence;
  final List<Offset>? landmarks;
  final List<double>? features;
  final DateTime timestamp;
  final String? error;

  const RecognitionResult({
    this.label,
    this.confidence,
    this.landmarks,
    this.features,
    required this.timestamp,
    this.error,
  });

  bool get hasHand => landmarks != null && landmarks!.length == 21;

  bool get hasError => error != null && error!.isNotEmpty;

  bool get hasSign => label != null && label!.isNotEmpty;
}

class MediaPipeService {
  HandLandmarkerPlugin? _plugin;
  final StreamController<RecognitionResult> _resultsController =
      StreamController<RecognitionResult>.broadcast();
  StreamSubscription<List<Hand>>? _landmarkSubscription;
  bool _isInitialized = false;

  // ---------------------------------------------------------------------------
  // GETTERS
  // ---------------------------------------------------------------------------

  bool get isInitialized => _isInitialized;

  Stream<RecognitionResult> get results => _resultsController.stream;

  // ---------------------------------------------------------------------------
  // INITIALIZE
  // ---------------------------------------------------------------------------

  Future<void> initialize() async {
    if (_isInitialized && _plugin != null) {
      return;
    }

    try {
      debugPrint('DeafConnect: Initializing MediaPipe...');

      final plugin = HandLandmarkerPlugin.create(
        numHands: 1,
        minHandDetectionConfidence: 0.5,
        delegate: HandLandmarkerDelegate.cpu,
      );

      _plugin = plugin;
      _landmarkSubscription = plugin.landmarkStream.listen(
        _onLandmarks,
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('DeafConnect: MediaPipe result stream error: $error');
          debugPrintStack(stackTrace: stackTrace);
          _emitError(error);
        },
      );

      _isInitialized = true;

      debugPrint('DeafConnect: MediaPipe ready.');
    } catch (e, stackTrace) {
      _plugin = null;
      _isInitialized = false;

      debugPrint('DeafConnect: MediaPipe initialization failed: $e');

      debugPrint(stackTrace.toString());

      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // PROCESS FRAME
  // ---------------------------------------------------------------------------

  void processFrame(CameraImage image, {required int sensorOrientation}) {
    if (!_isInitialized || _plugin == null) {
      _emitError('MediaPipe is not initialized.');
      return;
    }

    if (sensorOrientation != 0 &&
        sensorOrientation != 90 &&
        sensorOrientation != 180 &&
        sensorOrientation != 270) {
      _emitError('Invalid camera sensor orientation: $sensorOrientation');
      return;
    }

    try {
      _plugin!.processFrame(image, sensorOrientation);
    } catch (e, stackTrace) {
      debugPrint('DeafConnect: MediaPipe frame submission error: $e');
      debugPrintStack(stackTrace: stackTrace);
      _emitError(e);
    }
  }

  void _onLandmarks(List<Hand> hands) {
    final now = DateTime.now();

    try {
      if (hands.isEmpty) {
        _addResult(RecognitionResult(timestamp: now));
        return;
      }

      final hand = hands.first;
      if (hand.landmarks.length < 21) {
        _emitError(
          'MediaPipe returned ${hand.landmarks.length} landmarks instead of 21.',
        );
        return;
      }

      final landmarks = hand.landmarks.take(21).toList(growable: false);
      final points = List<Offset>.unmodifiable(
        landmarks.map(
          (landmark) => Offset(
            landmark.x.clamp(0.0, 1.0).toDouble(),
            landmark.y.clamp(0.0, 1.0).toDouble(),
          ),
        ),
      );
      final wrist = landmarks.first;
      final relativePoints = landmarks.map((landmark) {
        return [landmark.x - wrist.x, landmark.y - wrist.y, landmark.z];
      });

      var maxDistance = 0.0;
      for (final point in relativePoints) {
        final distance =
            point[0] * point[0] + point[1] * point[1] + point[2] * point[2];
        if (distance > maxDistance) {
          maxDistance = distance;
        }
      }

      final scale = maxDistance == 0 ? 1.0 : sqrt(maxDistance);
      final features = <double>[];
      for (final point in relativePoints) {
        features
          ..add(point[0] / scale)
          ..add(point[1] / scale)
          ..add(point[2] / scale);
      }

      _addResult(
        RecognitionResult(
          timestamp: now,
          landmarks: points,
          features: List<double>.unmodifiable(features),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('DeafConnect: MediaPipe result processing error: $error');
      debugPrintStack(stackTrace: stackTrace);
      _emitError(error);
    }
  }

  void _emitError(Object error) {
    _addResult(
      RecognitionResult(timestamp: DateTime.now(), error: error.toString()),
    );
  }

  void _addResult(RecognitionResult result) {
    if (!_resultsController.isClosed) {
      _resultsController.add(result);
    }
  }

  // ---------------------------------------------------------------------------
  // RESET
  // ---------------------------------------------------------------------------

  void resetStatistics() {}

  // ---------------------------------------------------------------------------
  // DISPOSE
  // ---------------------------------------------------------------------------

  void dispose() {
    unawaited(_landmarkSubscription?.cancel());
    _landmarkSubscription = null;
    _plugin?.dispose();
    _plugin = null;
    _isInitialized = false;
    unawaited(_resultsController.close());
  }
}
