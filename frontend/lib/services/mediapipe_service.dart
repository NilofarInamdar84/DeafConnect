// import 'dart:ui';

// import 'package:camera/camera.dart';
// import 'package:flutter/foundation.dart';
// import 'package:hand_landmarker/hand_landmarker.dart';

// /// Result returned by the Android MediaPipe hand detector.
// class RecognitionResult {
//   final String? label;
//   final double? confidence;
//   final List<Offset>? landmarks;
//   final DateTime timestamp;
//   final String? error;

//   const RecognitionResult({
//     this.label,
//     this.confidence,
//     this.landmarks,
//     required this.timestamp,
//     this.error,
//   });

//   bool get hasHand =>
//       landmarks != null &&
//       landmarks!.length == 21;

//   bool get hasError =>
//       error != null &&
//       error!.isNotEmpty;

//   bool get hasSign =>
//       label != null &&
//       label!.isNotEmpty;
// }

// /// Android MediaPipe Hand Landmarker service.
// ///
// /// Intended package:
// ///
// /// hand_landmarker: ^2.3.0
// ///
// /// Version 2.3.0 uses synchronous:
// ///
// /// plugin.detect(image, sensorOrientation)
// class MediaPipeService {
//   HandLandmarkerPlugin? _plugin;

//   bool _isInitialized = false;
//   bool _isDetecting = false;

//   List<Offset>? _lastLandmarks;

//   int _successfulFrames = 0;
//   int _emptyFrames = 0;
//   int _errorFrames = 0;
//   int _processedFrames = 0;
//   int _skippedFrames = 0;

//   DateTime? _lastSuccessTime;
//   DateTime? _lastErrorTime;

//   // ---------------------------------------------------------------------------
//   // STATUS
//   // ---------------------------------------------------------------------------

//   bool get isInitialized =>
//       _isInitialized;

//   bool get isDetecting =>
//       _isDetecting;

//   int get successfulFrames =>
//       _successfulFrames;

//   int get emptyFrames =>
//       _emptyFrames;

//   int get errorFrames =>
//       _errorFrames;

//   int get processedFrames =>
//       _processedFrames;

//   int get skippedFrames =>
//       _skippedFrames;

//   List<Offset>? get lastLandmarks =>
//       _lastLandmarks;

//   DateTime? get lastSuccessTime =>
//       _lastSuccessTime;

//   DateTime? get lastErrorTime =>
//       _lastErrorTime;

//   // ---------------------------------------------------------------------------
//   // INITIALIZE
//   // ---------------------------------------------------------------------------

//   Future<void> initialize() async {
//     if (_isInitialized &&
//         _plugin != null) {
//       return;
//     }

//     if (kIsWeb) {
//       _isInitialized = true;
//       return;
//     }

//     try {
//       debugPrint(
//         'DeafConnect: Creating MediaPipe HandLandmarker...',
//       );

//       /*
//        * Only one hand is needed by the current scanner.
//        *
//        * Requesting one hand instead of two reduces detector work and
//        * improves responsiveness on physical Android devices.
//        */
//       final plugin =
//           HandLandmarkerPlugin.create(
//         numHands: 1,

//         /*
//          * Moderate confidence keeps detection responsive while still
//          * allowing the hand to enter the frame naturally.
//          */
//         minHandDetectionConfidence: 0.35,

//         /*
//          * CPU is kept because this project is currently using
//          * hand_landmarker 2.3.0 and this is the stable configuration
//          * already working on the target Android device.
//          */
//         delegate:
//             HandLandmarkerDelegate.cpu,
//       );

//       _plugin = plugin;

//       _isInitialized = true;

//       debugPrint(
//         'DeafConnect: MediaPipe HandLandmarker ready.',
//       );
//     } catch (e, stackTrace) {
//       _plugin = null;
//       _isInitialized = false;

//       debugPrint(
//         'DeafConnect: MediaPipe initialization failed: $e',
//       );

//       debugPrint(
//         stackTrace.toString(),
//       );

//       rethrow;
//     }
//   }

//   // ---------------------------------------------------------------------------
//   // PROCESS FRAME
//   // ---------------------------------------------------------------------------

//   RecognitionResult processFrame(
//     CameraImage image, {
//     required int sensorOrientation,
//   }) {
//     final now = DateTime.now();

//     if (!_isInitialized ||
//         _plugin == null) {
//       _errorFrames++;
//       _lastErrorTime = now;

//       return RecognitionResult(
//         timestamp: now,
//         landmarks: null,
//         error:
//             'MediaPipe is not initialized.',
//       );
//     }

//     if (sensorOrientation != 0 &&
//         sensorOrientation != 90 &&
//         sensorOrientation != 180 &&
//         sensorOrientation != 270) {
//       _errorFrames++;
//       _lastErrorTime = now;

//       return RecognitionResult(
//         timestamp: now,
//         landmarks: null,
//         error:
//             'Invalid camera sensor orientation: '
//             '$sensorOrientation',
//       );
//     }

//     /*
//      * Never run two synchronous detector calls at once.
//      */
//     if (_isDetecting) {
//       _skippedFrames++;

//       return RecognitionResult(
//         timestamp: now,
//         landmarks: null,
//       );
//     }

//     _isDetecting = true;
//     _processedFrames++;

//     try {
//       /*
//        * MediaPipe 2.3.0 synchronous detection.
//        */
//       final List<Hand> hands =
//           _plugin!.detect(
//         image,
//         sensorOrientation,
//       );

//       // -----------------------------------------------------------------------
//       // NO HAND
//       // -----------------------------------------------------------------------

//       if (hands.isEmpty) {
//         _emptyFrames++;

//         _lastLandmarks = null;

//         return RecognitionResult(
//           timestamp: now,
//           landmarks: null,
//         );
//       }

//       // -----------------------------------------------------------------------
//       // FIRST HAND
//       // -----------------------------------------------------------------------

//       final Hand hand = hands.first;

//       if (hand.landmarks.length < 21) {
//         _errorFrames++;
//         _lastErrorTime = now;
//         _lastLandmarks = null;

//         return RecognitionResult(
//           timestamp: now,
//           landmarks: null,
//           error:
//               'MediaPipe returned '
//               '${hand.landmarks.length} landmarks '
//               'instead of 21.',
//         );
//       }

//       // -----------------------------------------------------------------------
//       // NORMALIZED LANDMARKS
//       // -----------------------------------------------------------------------

//       final List<Offset> points =
//           <Offset>[];

//       for (final landmark
//           in hand.landmarks.take(21)) {
//         final double x =
//             landmark.x
//                 .clamp(0.0, 1.0)
//                 .toDouble();

//         final double y =
//             landmark.y
//                 .clamp(0.0, 1.0)
//                 .toDouble();

//         points.add(
//           Offset(x, y),
//         );
//       }

//       if (points.length != 21) {
//         _errorFrames++;
//         _lastErrorTime = now;
//         _lastLandmarks = null;

//         return RecognitionResult(
//           timestamp: now,
//           landmarks: null,
//           error:
//               'MediaPipe returned an invalid '
//               'landmark count.',
//         );
//       }

//       _successfulFrames++;

//       _lastSuccessTime = now;

//       _lastLandmarks =
//           List<Offset>.unmodifiable(
//         points,
//       );

//       return RecognitionResult(
//         timestamp: now,
//         landmarks:
//             List<Offset>.unmodifiable(
//           points,
//         ),
//       );
//     } catch (e, stackTrace) {
//       _errorFrames++;
//       _lastErrorTime = now;

//       debugPrint(
//         'DeafConnect: MediaPipe detection error: $e',
//       );

//       debugPrint(
//         stackTrace.toString(),
//       );

//       return RecognitionResult(
//         timestamp: now,
//         landmarks: null,
//         error: e.toString(),
//       );
//     } finally {
//       _isDetecting = false;
//     }
//   }

//   // ---------------------------------------------------------------------------
//   // RESET STATISTICS
//   // ---------------------------------------------------------------------------

//   void resetStatistics() {
//     _successfulFrames = 0;
//     _emptyFrames = 0;
//     _errorFrames = 0;
//     _processedFrames = 0;
//     _skippedFrames = 0;

//     _lastSuccessTime = null;
//     _lastErrorTime = null;

//     _lastLandmarks = null;
//   }

//   // ---------------------------------------------------------------------------
//   // DISPOSE
//   // ---------------------------------------------------------------------------

//   void dispose() {
//     _plugin = null;
//     _isInitialized = false;
//     _isDetecting = false;
//     _lastLandmarks = null;
//   }
// }
export 'mediapipe_service_mobile.dart'
    if (dart.library.html) 'mediapipe_service_web.dart';