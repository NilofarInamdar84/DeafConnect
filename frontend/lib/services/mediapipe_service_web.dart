import 'dart:ui';

import 'package:camera/camera.dart';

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
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Stream<RecognitionResult> get results => const Stream.empty();

  bool get isDetecting => false;

  int get successfulFrames => 0;

  int get emptyFrames => 0;

  int get errorFrames => 0;

  int get processedFrames => 0;

  int get skippedFrames => 0;

  List<Offset>? get lastLandmarks => null;

  DateTime? get lastSuccessTime => null;

  DateTime? get lastErrorTime => null;

  Future<void> initialize() async {
    /*
     * IMPORTANT:
     *
     * hand_landmarker is NOT imported on Web.
     *
     * Web recognition continues through your existing
     * web_collection.dart implementation.
     */
    _isInitialized = true;
  }

  void processFrame(CameraImage image, {required int sensorOrientation}) {}

  void resetStatistics() {}

  void dispose() {
    _isInitialized = false;
  }
}
