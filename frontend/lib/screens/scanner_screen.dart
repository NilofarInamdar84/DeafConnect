import 'dart:async';
import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/mediapipe_service.dart';
import '../services/prediction_service.dart';
import '../services/sign_messages.dart';
import '../services/sign_prediction_stabilizer.dart';
import '../services/web_collection.dart';
import '../app_theme.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  static const Color _deepPurple = Color(0xFF642D72);
  static const Color _darkPink = Color(0xFF982E72);
  static const Color _rosePink = Color(0xFFC64D79);
  static const Color _background = Color(0xFFFFF8FC);
  static const Color _accent = _darkPink;
  static const Color _ink = Color(0xFF321A36);
  static const Color _muted = Color(0xFF806B83);
  static const Color _line = Color(0xFFEADCEB);
  static const double _minimumPredictionConfidence = 0.35;
  static const double _minimumPredictionMargin = 0.05;

  final MediaPipeService _mediaPipeService = MediaPipeService();
  final GlobalKey _cameraKey = GlobalKey();
  StreamSubscription<RecognitionResult>? _recognitionSubscription;
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  int _cameraIndex = 0;
  bool _initializing = true;
  bool _scanning = false;
  bool _webReady = false;
  bool _switchingCamera = false;
  bool _lifecycleChanging = false;
  String? _error;
  final ValueNotifier<RecognitionResult?> _recognition = ValueNotifier(null);
  String? _predictedLabel;
  String? _candidateLabel;
  double? _candidateConfidence;
  String? _predictionError;
  final SignPredictionStabilizer _predictionStabilizer =
      SignPredictionStabilizer();
  bool _predictionInProgress = false;
  bool _handDetected = false;
  int _predictionRequestId = 0;
  DateTime _lastPredictionTime = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _nextPredictionAttempt = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _webTimer;
  Rect? _lastCameraRect;
  DateTime _lastFrameTime = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastHandDetectedAt = DateTime.fromMillisecondsSinceEpoch(0);
  List<Offset>? _displayedLandmarks;
  int _receivedCameraFrames = 0;
  late final AnimationController _landmarkAnimationController;
  List<Offset>? _landmarkFrom;
  List<Offset>? _landmarkTo;

  // ---------------------------------------------------------------------------
  // GETTERS
  // ---------------------------------------------------------------------------

  bool get _hasMultipleCameras => _cameras.length > 1;

  bool get _cameraReady {
    if (_initializing || _error != null) {
      return false;
    }

    if (kIsWeb) {
      return _webReady;
    }

    final controller = _controller;

    return controller != null && controller.value.isInitialized;
  }

  // ---------------------------------------------------------------------------
  // INIT
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _landmarkAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 70),
    );

    _initialize();
  }

  Future<void> _initialize() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _initializing = true;
      _error = null;
    });

    try {
      if (kIsWeb) {
        await _initializeWeb();
      } else {
        await _initializeAndroid();
      }
    } catch (e, stackTrace) {
      debugPrint('DeafConnect: Initialization error: $e');
      debugPrint(stackTrace.toString());

      if (!mounted) {
        return;
      }

      setState(() {
        _initializing = false;
        _error = e.toString();
      });
    }
  }

  // ---------------------------------------------------------------------------
  Future<void> _initializeAndroid() async {
    try {
      debugPrint('DeafConnect: Initializing Android camera...');

      final permission = await Permission.camera.request();

      if (!permission.isGranted) {
        throw Exception('Camera permission was denied.');
      }

      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('No camera was found.');
      }

      _cameras = cameras;

      final frontIndex = cameras.indexWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      );

      _cameraIndex = frontIndex >= 0 ? frontIndex : 0;

      debugPrint('DeafConnect: Found ${cameras.length} camera(s).');

      await _createCamera(cameras[_cameraIndex]);

      if (!mounted) {
        return;
      }

      setState(() {
        _initializing = false;
        _error = null;
      });

      await WidgetsBinding.instance.endOfFrame;

      if (mounted) {
        await _startScanner();
      }
    } catch (e, stackTrace) {
      debugPrint('DeafConnect: Android camera initialization ERROR: $e');

      debugPrint(stackTrace.toString());

      if (!mounted) {
        return;
      }

      setState(() {
        _initializing = false;
        _error = e.toString();
      });
    }
  }

  // ---------------------------------------------------------------------------
  // WEB INITIALIZATION
  // ---------------------------------------------------------------------------

  Future<void> _initializeWeb() async {
    try {
      debugPrint('DeafConnect: Initializing Web camera...');

      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('No browser camera was found.');
      }

      _cameras = cameras;

      final frontIndex = cameras.indexWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      );

      _cameraIndex = frontIndex >= 0 ? frontIndex : 0;

      debugPrint(
        'DeafConnect: Web camera count: '
        '${cameras.length}',
      );

      await _createCamera(cameras[_cameraIndex]);

      if (!mounted) {
        return;
      }

      /*
     * CameraPreview must actually enter the Flutter widget tree
     * before web_camera.js searches for its <video>.
     */
      setState(() {
        _initializing = false;
        _error = null;
        _webReady = false;
      });

      await WidgetsBinding.instance.endOfFrame;

      await Future<void>.delayed(const Duration(milliseconds: 500));

      /*
     * Start the JavaScript MediaPipe bridge.
     *
     * web_camera.js will wait for the actual Flutter video element.
     */
      final started = await _startWebWithRetry();

      if (!mounted) {
        return;
      }

      if (!started) {
        setState(() {
          _webReady = false;
          _error = 'Browser camera video could not be started.';
        });

        return;
      }

      setState(() {
        _webReady = true;
        _error = null;
      });

      await WidgetsBinding.instance.endOfFrame;

      _updateWebRect(force: true);

      _webTimer?.cancel();

      _webTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
        _pollWeb();
      });

      /*
     * Web scanning can start automatically once the
     * camera and MediaPipe bridge are ready.
     */
      if (mounted) {
        await _startScanner();
      }

      debugPrint('DeafConnect: Web camera + MediaPipe ready.');
    } catch (e, stackTrace) {
      debugPrint('DeafConnect: Web initialization ERROR: $e');

      debugPrint(stackTrace.toString());

      if (!mounted) {
        return;
      }

      setState(() {
        _initializing = false;
        _webReady = false;
        _error = e.toString();
      });
    }
  }

  // ---------------------------------------------------------------------------
  // CREATE CAMERA
  // ---------------------------------------------------------------------------

  Future<void> _createCamera(CameraDescription camera) async {
    final oldController = _controller;

    debugPrint('DeafConnect: Creating camera: ${camera.name}');

    debugPrint('DeafConnect: Lens direction: ${camera.lensDirection}');

    debugPrint(
      'DeafConnect: Sensor orientation: '
      '${camera.sensorOrientation}°',
    );

    /*
   * IMPORTANT:
   *
   * Web and Android need different camera configurations.
   *
   * Android:
   *   HIGH + YUV420
   *   -> preserves hand detail for stable landmark classification.
   *
   * Web:
   *   MAX + JPEG
   *   -> lets camera_web create a proper browser video stream.
   *
   * web_camera.js uses Flutter's CameraPreview <video>.
   */
    final CameraController controller;

    if (kIsWeb) {
      controller = CameraController(
        camera,
        ResolutionPreset.max,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
    } else {
      controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
    }

    _controller = controller;

    try {
      await controller.initialize();

      debugPrint('DeafConnect: Camera initialized.');

      debugPrint(
        'DeafConnect: Preview size: '
        '${controller.value.previewSize}',
      );

      debugPrint(
        'DeafConnect: Aspect ratio: '
        '${controller.value.aspectRatio}',
      );

      debugPrint(
        'DeafConnect: Is initialized: '
        '${controller.value.isInitialized}',
      );

      /*
     * Dispose the previous controller only after the
     * new camera has initialized successfully.
     */
      if (oldController != null && oldController != controller) {
        try {
          if (oldController.value.isStreamingImages) {
            await oldController.stopImageStream();
          }
        } catch (_) {}

        try {
          await oldController.dispose();
        } catch (_) {}
      }

      /*
     * MediaPipe native implementation is Android only.
     *
     * Web uses web_camera.js.
     */
      if (!kIsWeb) {
        await _mediaPipeService.initialize();
        _recognitionSubscription ??= _mediaPipeService.results.listen(
          _onRecognitionResult,
        );

        debugPrint('DeafConnect: Android MediaPipe initialized.');
      }

      /*
     * On Web, give camera_web one complete frame/layout cycle
     * before web_camera.js searches for the <video>.
     */
      if (kIsWeb) {
        await WidgetsBinding.instance.endOfFrame;

        await Future<void>.delayed(const Duration(milliseconds: 300));

        debugPrint('DeafConnect: Web CameraPreview should now be ready.');
      }
    } catch (e, stackTrace) {
      debugPrint('DeafConnect: Camera initialization ERROR: $e');

      debugPrint(stackTrace.toString());

      try {
        await controller.dispose();
      } catch (_) {}

      if (identical(_controller, controller)) {
        _controller = null;
      }

      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // WEB CAMERA
  // ---------------------------------------------------------------------------

  Future<bool> _startWebWithRetry() async {
    const maxAttempts = 30;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      if (!mounted) {
        return false;
      }

      debugPrint(
        'DeafConnect: Starting Web MediaPipe '
        'attempt $attempt/$maxAttempts...',
      );

      try {
        final started = await startWebCamera();

        if (started) {
          debugPrint('DeafConnect: Web MediaPipe started.');

          return true;
        }
      } catch (e) {
        debugPrint(
          'DeafConnect: Web MediaPipe attempt '
          '$attempt failed: $e',
        );
      }

      if (attempt < maxAttempts) {
        await Future<void>.delayed(const Duration(milliseconds: 300));

        await WidgetsBinding.instance.endOfFrame;
      }
    }

    debugPrint(
      'DeafConnect: Web MediaPipe failed after '
      '$maxAttempts attempts.',
    );

    return false;
  }

  // ---------------------------------------------------------------------------
  // START SCANNER
  // ---------------------------------------------------------------------------

  Future<void> _startScanner() async {
    if (_lifecycleChanging) {
      return;
    }

    _predictedLabel = null;
    _candidateLabel = null;
    _candidateConfidence = null;
    _predictionError = null;
    _predictionStabilizer.reset();
    _predictionRequestId++;
    _predictionInProgress = false;
    _setHandDetected(false);
    _lastPredictionTime = DateTime.fromMillisecondsSinceEpoch(0);
    _nextPredictionAttempt = DateTime.fromMillisecondsSinceEpoch(0);
    _lastHandDetectedAt = DateTime.fromMillisecondsSinceEpoch(0);

    if (kIsWeb) {
      if (!_webReady) {
        return;
      }

      if (mounted) {
        setState(() {
          _scanning = true;
        });
      }

      try {
        await startWebCamera();

        await WidgetsBinding.instance.endOfFrame;

        _updateWebRect(force: true);
      } catch (e) {
        debugPrint('DeafConnect: Web scanner start error: $e');
      }

      return;
    }

    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (controller.value.isStreamingImages) {
      if (mounted) {
        setState(() {
          _scanning = true;
        });
      }

      return;
    }

    if (mounted) {
      setState(() {
        _scanning = true;
        _error = null;
      });
    }

    _recognition.value = null;

    _mediaPipeService.resetStatistics();

    _lastFrameTime = DateTime.fromMillisecondsSinceEpoch(0);

    _receivedCameraFrames = 0;

    _landmarkAnimationController.stop();

    _landmarkFrom = null;
    _landmarkTo = null;
    _displayedLandmarks = null;

    try {
      await controller.startImageStream(_onCameraFrame);

      debugPrint('DeafConnect: Android scanner started.');
    } catch (e, stackTrace) {
      debugPrint('DeafConnect: Could not start camera stream: $e');

      debugPrint(stackTrace.toString());

      if (!mounted) {
        return;
      }

      setState(() {
        _scanning = false;
        _error = 'Could not start camera stream: $e';
      });
    }
  }

  // ---------------------------------------------------------------------------
  // STOP SCANNER
  // ---------------------------------------------------------------------------

  Future<void> _stopScanner() async {
    if (kIsWeb) {
      try {
        stopWebCamera();
      } catch (_) {}

      if (!mounted) {
        return;
      }

      setState(() {
        _scanning = false;
        _handDetected = false;
        _predictedLabel = null;
        _candidateLabel = null;
        _candidateConfidence = null;
        _predictionError = null;
      });
      _resetPredictionState();

      return;
    }

    final controller = _controller;

    if (controller != null) {
      try {
        if (controller.value.isStreamingImages) {
          await controller.stopImageStream();
        }
      } catch (e) {
        debugPrint('DeafConnect: stop stream error: $e');
      }
    }

    _landmarkAnimationController.stop();

    _landmarkFrom = null;
    _landmarkTo = null;

    if (!mounted) {
      return;
    }

    setState(() {
      _scanning = false;
      _handDetected = false;
      _displayedLandmarks = null;
      _predictedLabel = null;
      _candidateLabel = null;
      _candidateConfidence = null;
      _predictionError = null;
    });
    _resetPredictionState();
    _recognition.value = null;
  }

  // ---------------------------------------------------------------------------
  // CAMERA FRAME
  // ---------------------------------------------------------------------------

  void _onCameraFrame(CameraImage image) {
    _receivedCameraFrames++;

    if (_receivedCameraFrames % 180 == 0) {
      debugPrint(
        'DeafConnect: processed camera frames: $_receivedCameraFrames',
      );
    }

    if (!_scanning) {
      return;
    }

    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    final now = DateTime.now();

    /*
     * Limit frame submissions while MediaPipe runs inference asynchronously.
     */
    if (now.difference(_lastFrameTime) < const Duration(milliseconds: 100)) {
      return;
    }

    _lastFrameTime = now;

    try {
      _mediaPipeService.processFrame(
        image,
        sensorOrientation: controller.description.sensorOrientation,
      );
    } catch (e, stackTrace) {
      debugPrint('DeafConnect: CAMERA/MediaPipe callback ERROR: $e');

      debugPrint(stackTrace.toString());

      if (mounted && _scanning) {
        _recognition.value = RecognitionResult(
          timestamp: DateTime.now(),
          error: e.toString(),
        );
      }
    }
  }

  void _onRecognitionResult(RecognitionResult result) {
    if (!mounted || !_scanning) {
      return;
    }

    final landmarks = result.landmarks;

    final hasRecentHand =
        result.timestamp.difference(_lastHandDetectedAt) <
        const Duration(milliseconds: 400);

    if (result.hasHand && landmarks != null && landmarks.length == 21) {
      _lastHandDetectedAt = result.timestamp;
      _setHandDetected(true);
      _setLandmarkTarget(landmarks);
      if (result.features?.length == 63) {
        unawaited(_predictFeatures(result.features!));
      }
    } else if (!hasRecentHand) {
      _landmarkAnimationController.stop();
      _landmarkFrom = null;
      _landmarkTo = null;
      _displayedLandmarks = null;
      if (_handDetected) {
        _setHandDetected(false);
        _resetPredictionState(clearLabel: true);
      }
    }

    _recognition.value = RecognitionResult(
      timestamp: result.timestamp,
      landmarks: _paintLandmarks(),
      error: result.error,
    );
  }

  // ---------------------------------------------------------------------------
  // LANDMARK SMOOTHING
  // ---------------------------------------------------------------------------

  void _setLandmarkTarget(List<Offset> next) {
    if (next.length != 21) {
      return;
    }

    final current = _paintLandmarks();

    if (current == null || current.length != 21) {
      _landmarkFrom = List<Offset>.unmodifiable(next);

      _landmarkTo = List<Offset>.unmodifiable(next);

      _displayedLandmarks = List<Offset>.unmodifiable(next);

      _landmarkAnimationController.value = 1.0;

      return;
    }

    _landmarkFrom = List<Offset>.unmodifiable(current);

    _landmarkTo = List<Offset>.unmodifiable(next);

    _displayedLandmarks = _landmarkFrom;

    _landmarkAnimationController.forward(from: 0.0);
  }

  List<Offset>? _paintLandmarks() {
    final from = _landmarkFrom;
    final to = _landmarkTo;

    if (from == null || to == null || from.length != 21 || to.length != 21) {
      return _displayedLandmarks;
    }

    final progress = Curves.easeOutCubic.transform(
      _landmarkAnimationController.value.clamp(0.0, 1.0),
    );

    return List<Offset>.generate(21, (index) {
      final a = from[index];
      final b = to[index];

      return Offset(
        a.dx + (b.dx - a.dx) * progress,
        a.dy + (b.dy - a.dy) * progress,
      );
    }, growable: false);
  }

  // ---------------------------------------------------------------------------
  // SWITCH CAMERA
  // ---------------------------------------------------------------------------

  Future<void> _switchCamera() async {
    if (!_hasMultipleCameras ||
        _switchingCamera ||
        !_cameraReady ||
        _lifecycleChanging) {
      return;
    }

    final wasScanning = _scanning;

    final currentLens = _cameras[_cameraIndex].lensDirection;

    final oppositeIndex = _cameras.indexWhere(
      (camera) =>
          camera.lensDirection != currentLens &&
          camera.lensDirection != CameraLensDirection.external,
    );

    final nextIndex = oppositeIndex >= 0
        ? oppositeIndex
        : (_cameraIndex + 1) % _cameras.length;

    setState(() {
      _switchingCamera = true;
    });

    try {
      await _stopScanner();

      if (mounted) {
        setState(() {
          _initializing = true;
          _error = null;
        });
      }

      _cameraIndex = nextIndex;

      await _createCamera(_cameras[_cameraIndex]);

      if (!mounted) {
        return;
      }

      setState(() {
        _initializing = false;
        _error = null;
        _webReady = false;
      });

      if (wasScanning) {
        await _startScanner();
      }
    } catch (e, stackTrace) {
      debugPrint('DeafConnect: Camera switch error: $e');

      debugPrint(stackTrace.toString());

      if (!mounted) {
        return;
      }

      setState(() {
        _initializing = false;
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _switchingCamera = false;
        });
      }
    }
  }

  // ---------------------------------------------------------------------------
  // WEB RECTANGLE
  // ---------------------------------------------------------------------------

  void _updateWebRect({bool force = false}) {
    if (!kIsWeb || !_webReady) {
      return;
    }

    final renderObject = _cameraKey.currentContext?.findRenderObject();

    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return;
    }

    final topLeft = renderObject.localToGlobal(Offset.zero);

    final rect = topLeft & renderObject.size;

    if (!force && rect == _lastCameraRect) {
      return;
    }

    _lastCameraRect = rect;

    setWebCameraRect(rect.left, rect.top, rect.width, rect.height);
  }

  // ---------------------------------------------------------------------------
  // WEB POLLING
  // ---------------------------------------------------------------------------

  Future<void> _pollWeb() async {
    if (!mounted) {
      return;
    }

    final features = webLatestFeatures();

    if (features != null && features.length == 63) {
      _setHandDetected(true);
      await _predictFeatures(features);
    } else {
      if (_handDetected) {
        _setHandDetected(false);
        _resetPredictionState(clearLabel: true);
      }
    }

    _updateWebRect();
  }

  void _setHandDetected(bool detected) {
    if (_handDetected == detected) {
      return;
    }

    _handDetected = detected;
    if (kIsWeb && mounted) {
      setState(() {});
    }
  }

  Future<void> _predictFeatures(List<double> features) async {
    final now = DateTime.now();
    final elapsed = now.difference(_lastPredictionTime).inMilliseconds;

    if (_predictionInProgress ||
        elapsed < 100 ||
        now.isBefore(_nextPredictionAttempt)) {
      return;
    }

    final requestId = ++_predictionRequestId;
    _predictionInProgress = true;
    _lastPredictionTime = now;

    try {
      final prediction = await PredictionService.predict(features);

      if (!mounted || !_scanning || requestId != _predictionRequestId) {
        return;
      }

      _nextPredictionAttempt = DateTime.fromMillisecondsSinceEpoch(0);
      if (_predictionError != null) {
        setState(() {
          _predictionError = null;
        });
      }

      if (prediction.confidence < _minimumPredictionConfidence ||
          prediction.margin < _minimumPredictionMargin) {
        _predictionStabilizer.reset();
        if (_candidateLabel != null || _candidateConfidence != null) {
          setState(() {
            _candidateLabel = null;
            _candidateConfidence = null;
          });
        }

        return;
      }

      final confirmed = _predictionStabilizer.observe(
        prediction.label,
        timestamp: now,
      );
      final stableCandidate = _predictionStabilizer.candidateLabel;
      if (_candidateLabel != stableCandidate ||
          (stableCandidate != null &&
              _candidateConfidence != prediction.confidence)) {
        setState(() {
          _candidateLabel = stableCandidate;
          _candidateConfidence = stableCandidate == null
              ? null
              : prediction.confidence;
        });
      }

      if (!confirmed) {
        return;
      }

      if (prediction.label != _predictedLabel || _candidateLabel != null) {
        setState(() {
          _predictedLabel = prediction.label;
          _candidateLabel = null;
          _candidateConfidence = null;
        });
      }

      debugPrint(
        'DeafConnect: Predicted sign: ${prediction.label} '
        '(${(prediction.confidence * 100).round()}%)',
      );
    } on PredictionServiceException catch (error) {
      if (!mounted || !_scanning || requestId != _predictionRequestId) {
        return;
      }

      _predictionStabilizer.reset();
      _nextPredictionAttempt = DateTime.now().add(const Duration(seconds: 3));
      if (_predictionError != error.message) {
        setState(() {
          _predictionError = error.message;
          _predictedLabel = null;
          _candidateLabel = null;
          _candidateConfidence = null;
        });
      }
    } catch (error, stackTrace) {
      debugPrint('DeafConnect: Unexpected sign prediction error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (mounted && _scanning && requestId == _predictionRequestId) {
        _predictionStabilizer.reset();
        _nextPredictionAttempt = DateTime.now().add(const Duration(seconds: 3));
        setState(() {
          _predictionError =
              'Sign recognition failed. Check the backend connection.';
          _predictedLabel = null;
          _candidateLabel = null;
          _candidateConfidence = null;
        });
      }
    } finally {
      if (requestId == _predictionRequestId) {
        _predictionInProgress = false;
      }
    }
  }

  void _resetPredictionState({bool clearLabel = false}) {
    _predictionRequestId++;
    _predictionInProgress = false;
    _predictionStabilizer.reset();
    _lastPredictionTime = DateTime.fromMillisecondsSinceEpoch(0);
    if (clearLabel) {
      _predictedLabel = null;
      _candidateLabel = null;
      _candidateConfidence = null;
    }
  }

  String _predictionHelpMessage(String error) {
    if (error.startsWith('Cannot reach')) {
      return 'Start the recognition API and use the VS Code frontend launch '
          'configuration so USB port forwarding is set up. For Wi-Fi, set '
          'DEAFCONNECT_API_URL to the computer IP.';
    }

    return error;
  }

  // ---------------------------------------------------------------------------
  // APP LIFECYCLE
  // ---------------------------------------------------------------------------

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (kIsWeb) {
      return;
    }

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      unawaited(_handleCameraPause());
    }

    if (state == AppLifecycleState.resumed) {
      unawaited(_handleCameraResume());
    }
  }

  Future<void> _handleCameraPause() async {
    if (_lifecycleChanging) {
      return;
    }

    _lifecycleChanging = true;

    try {
      await _stopScanner();

      final controller = _controller;

      if (controller != null) {
        try {
          await controller.dispose();
        } catch (_) {}
      }

      _controller = null;
    } finally {
      _lifecycleChanging = false;
    }
  }

  Future<void> _handleCameraResume() async {
    if (_lifecycleChanging) {
      return;
    }

    if (_controller != null) {
      return;
    }

    await _initialize();
  }

  // ---------------------------------------------------------------------------
  // DISPOSE
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _scanning = false;

    _webTimer?.cancel();
    unawaited(_recognitionSubscription?.cancel());
    _recognitionSubscription = null;

    if (kIsWeb) {
      try {
        stopWebCamera();
      } catch (_) {}
    }

    final controller = _controller;

    if (controller != null) {
      try {
        if (controller.value.isStreamingImages) {
          controller.stopImageStream();
        }
      } catch (_) {}

      try {
        controller.dispose();
      } catch (_) {}
    }

    _landmarkAnimationController.dispose();
    _recognition.dispose();

    _mediaPipeService.dispose();

    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cameraHeight = (constraints.maxHeight * 0.46).clamp(230.0, 430.0);

        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            toolbarHeight: 82,
            titleSpacing: 20,
            flexibleSpace: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    border: Border(
                      bottom: BorderSide(
                        color: _rosePink.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Sign scanner',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 24,
                    height: 1.05,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'AI-powered sign recognition',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
            actions: [
              if (_hasMultipleCameras)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: IconButton(
                      onPressed: _cameraReady && !_switchingCamera
                          ? _switchCamera
                          : null,
                      tooltip: 'Switch camera',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.62),
                        foregroundColor: _darkPink,
                        disabledForegroundColor: _muted.withValues(alpha: 0.5),
                        side: BorderSide(
                          color: _rosePink.withValues(alpha: 0.20),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(17),
                        ),
                        fixedSize: const Size(48, 48),
                      ),
                      icon: _switchingCamera
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _darkPink,
                              ),
                            )
                          : const Icon(Icons.flip_camera_ios_rounded, size: 21),
                    ),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _status(),
                      const SizedBox(height: 16),
                      SizedBox(height: cameraHeight, child: _cameraView()),
                      const SizedBox(height: 18),
                      _controls(),
                      const SizedBox(height: 16),
                      _resultCard(),
                      const SizedBox(height: 18),
                      _scanningTipsCard(),
                      const SizedBox(height: 14),
                      _supportedSignsCard(),
                      const SizedBox(height: 14),
                      _recognitionInfoCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // EXTRA SCANNER GUIDANCE
  // These informational sections extend the screen without changing the
  // camera, MediaPipe, prediction, or lifecycle pipeline.
  // ---------------------------------------------------------------------------

  Widget _scanningTipsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _rosePink.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: _deepPurple.withValues(alpha: 0.045),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_deepPurple, _darkPink, _rosePink],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.tips_and_updates_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Get the best results',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'A few simple scanning tips',
                      style: TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          _tipRow(
            icon: Icons.wb_sunny_outlined,
            title: 'Use clear lighting',
            description: 'Keep your hand bright and avoid strong backlighting.',
          ),
          const SizedBox(height: 13),
          _tipRow(
            icon: Icons.back_hand_outlined,
            title: 'Keep your full hand visible',
            description:
                'Fit your palm and fingertips inside the camera frame.',
          ),
          const SizedBox(height: 13),
          _tipRow(
            icon: Icons.motion_photos_pause_outlined,
            title: 'Hold each sign briefly',
            description: 'Make the gesture clearly and pause for recognition.',
          ),
        ],
      ),
    );
  }

  Widget _tipRow({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: _rosePink.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: _darkPink, size: 18),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _supportedSignsCard() {
    const signs = <({String label, String description, IconData icon})>[
      (
        label: 'HELLO',
        description: 'Greeting',
        icon: Icons.waving_hand_rounded,
      ),
      (
        label: 'THANK YOU',
        description: 'Gratitude',
        icon: Icons.favorite_rounded,
      ),
      (
        label: 'YES',
        description: 'Agreement',
        icon: Icons.check_circle_rounded,
      ),
      (
        label: 'NO',
        description: 'Negative response',
        icon: Icons.block_rounded,
      ),
      (
        label: 'HELP',
        description: 'Request assistance',
        icon: Icons.volunteer_activism_rounded,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _rosePink.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Signs in your current model',
            style: TextStyle(
              color: _ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'These labels are shown by the existing recognition interface.',
            style: TextStyle(color: _muted, fontSize: 11, height: 1.4),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: signs
                .map((sign) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: _rosePink.withValues(alpha: 0.075),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _rosePink.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(sign.icon, color: _darkPink, size: 16),
                        const SizedBox(width: 7),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              sign.label,
                              style: const TextStyle(
                                color: _deepPurple,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              sign.description,
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                })
                .toList(growable: false),
          ),
        ],
      ),
    );
  }

  Widget _recognitionInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _deepPurple.withValues(alpha: 0.96),
            _darkPink.withValues(alpha: 0.96),
            _rosePink.withValues(alpha: 0.96),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _darkPink.withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 23),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Designed for accessible communication',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'DeafConnect displays a prediction from the configured model. '
                  'Recognition may vary with lighting, hand position, and the '
                  'signs used to train the model.',
                  style: TextStyle(
                    color: Color(0xFFFCEAF4),
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STATUS
  // ---------------------------------------------------------------------------

  Widget _status() {
    final active = _scanning;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _rosePink.withValues(alpha: 0.13)),
        boxShadow: [
          BoxShadow(
            color: _deepPurple.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: active
                    ? const [_deepPurple, _darkPink, _rosePink]
                    : [
                        _deepPurple.withValues(alpha: 0.10),
                        _rosePink.withValues(alpha: 0.12),
                      ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              active
                  ? Icons.center_focus_strong_rounded
                  : Icons.pan_tool_alt_rounded,
              size: 21,
              color: active ? Colors.white : _darkPink,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active
                      ? 'Place your hand in the frame'
                      : 'Ready when you are',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Keep your hand clearly visible',
                  style: TextStyle(color: _muted, fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: active ? _darkPink : _deepPurple.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (active) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  active ? 'LIVE' : 'READY',
                  style: TextStyle(
                    color: active ? Colors.white : _deepPurple,
                    fontSize: 9,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CAMERA FRAME
  // ---------------------------------------------------------------------------

  Widget _cameraFrame(Widget child) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.88),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: _deepPurple.withValues(alpha: 0.16),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  // ---------------------------------------------------------------------------
  // CAMERA VIEW
  // ---------------------------------------------------------------------------

  Widget _cameraView() {
    if (_initializing) {
      return _cameraFrame(
        const Center(
          child: SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: _accent),
          ),
        ),
      );
    }

    if (_error != null) {
      return _cameraFrame(_errorView());
    }

    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return _cameraFrame(
        const Center(
          child: CircularProgressIndicator(strokeWidth: 2.5, color: _accent),
        ),
      );
    }

    final previewSize = controller.value.previewSize;

    if (previewSize == null) {
      return _cameraFrame(
        const Center(
          child: Text(
            'Camera preview unavailable',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return _cameraFrame(
      Container(
        key: _cameraKey,
        color: Colors.black,
        child: Center(
          child: AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: CameraPreview(
              controller,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  /*
                 * Android:
                 * Flutter draws the 21-point MediaPipe skeleton.
                 *
                 * Web:
                 * web_camera.js draws the skeleton.
                 */
                  if (!kIsWeb)
                    RepaintBoundary(
                      child: IgnorePointer(
                        child: ValueListenableBuilder<RecognitionResult?>(
                          valueListenable: _recognition,
                          builder: (context, recognition, child) {
                            return AnimatedBuilder(
                              animation: _landmarkAnimationController,
                              builder: (context, child) {
                                return CustomPaint(
                                  size: Size.infinite,
                                  painter: _LandmarkPainter(
                                    landmarks:
                                        _paintLandmarks() ??
                                        recognition?.landmarks,
                                    previewSize: previewSize,
                                    sensorOrientation: controller
                                        .description
                                        .sensorOrientation,
                                    lensDirection:
                                        controller.description.lensDirection,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),

                  const _ScannerCorners(),

                  if (kIsWeb)
                    Positioned(
                      top: 14,
                      left: 14,
                      child: _CameraLiveBadge(
                        active: _scanning,
                        detected: _handDetected,
                      ),
                    )
                  else
                    Positioned(
                      top: 14,
                      left: 14,
                      child: ValueListenableBuilder<RecognitionResult?>(
                        valueListenable: _recognition,
                        builder: (context, recognition, child) {
                          return _CameraLiveBadge(
                            active: _scanning,
                            detected: recognition?.hasHand ?? false,
                          );
                        },
                      ),
                    ),

                  ValueListenableBuilder<RecognitionResult?>(
                    valueListenable: _recognition,
                    builder: (context, recognition, child) {
                      final error = recognition?.error;
                      if (error == null || error.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: _DetectionError(message: error),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ERROR VIEW
  // ---------------------------------------------------------------------------

  Widget _errorView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: 0,
                maxWidth: constraints.maxWidth,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppPalette.palePink,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.videocam_off_rounded,
                      color: _accent,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Camera unavailable',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * 0.88,
                    ),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      softWrap: true,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _initialize,
                    icon: const Icon(Icons.refresh_rounded, size: 19),
                    label: const Text(
                      'Try again',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: _accent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(140, 46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // CONTROLS
  // ---------------------------------------------------------------------------

  Widget _controls() {
    final scanning = _scanning;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: _cameraReady
                      ? (scanning ? _stopScanner : _startScanner)
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: scanning ? _deepPurple : _darkPink,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFE5EAE6),
                    disabledForegroundColor: const Color(0xFF9AA49D),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        scanning
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        scanning ? 'Stop scanning' : 'Start scanning',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_hasMultipleCameras) ...[
              const SizedBox(width: 10),
              SizedBox(
                height: 54,
                width: 54,
                child: IconButton(
                  onPressed: _cameraReady && !_switchingCamera
                      ? _switchCamera
                      : null,
                  tooltip: 'Switch camera',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _ink,
                    disabledBackgroundColor: const Color(0xFFE5EAE6),
                    disabledForegroundColor: const Color(0xFF9AA49D),
                    side: BorderSide(color: _rosePink.withValues(alpha: 0.20)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: _switchingCamera
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.flip_camera_android_rounded, size: 21),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // RESULT CARD
  // ---------------------------------------------------------------------------

  Widget _resultCard() {
    return ValueListenableBuilder<RecognitionResult?>(
      valueListenable: _recognition,
      builder: (context, recognition, child) {
        final detected = kIsWeb ? _handDetected : recognition?.hasHand ?? false;
        final predictedLabel = _predictedLabel;
        final candidateLabel = _candidateLabel;
        final candidateConfidence = _candidateConfidence;
        final predictionError = _predictionError;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: detected ? _rosePink.withValues(alpha: 0.45) : _line,
            ),
            boxShadow: [
              BoxShadow(
                color: _deepPurple.withValues(alpha: 0.045),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 90),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: detected
                      ? _rosePink.withValues(alpha: 0.13)
                      : _deepPurple.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 90),
                  child: Icon(
                    detected
                        ? Icons.back_hand_rounded
                        : Icons.pan_tool_alt_outlined,
                    key: ValueKey(detected),
                    color: detected ? _accent : _muted,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 90),
                  child: Column(
                    key: ValueKey(
                      '${detected}_${_predictedLabel}_${candidateLabel}_$predictionError',
                    ),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SIGN RECOGNITION',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        predictedLabel != null
                            ? SignMessages.displayLabel(predictedLabel)
                            : candidateLabel != null
                            ? 'Possible sign: ${SignMessages.displayLabel(candidateLabel)}'
                            : predictionError != null
                            ? 'Recognition unavailable'
                            : detected
                            ? 'Hand detected'
                            : _scanning
                            ? 'Looking for a hand'
                            : 'Ready to scan',
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        predictedLabel != null
                            ? SignMessages.forLabel(predictedLabel)
                            : candidateLabel != null
                            ? 'Hold steady to confirm this sign '
                                  '(${((candidateConfidence ?? 0) * 100).round()}% confidence).'
                            : predictionError != null
                            ? _predictionHelpMessage(predictionError)
                            : detected
                            ? 'Hold the sign steady for recognition'
                            : _scanning
                            ? 'Keep your full hand in view'
                            : 'Start scanning to read a sign',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: detected ? _rosePink : const Color(0xFFD9C9DB),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================================
// CAMERA LIVE BADGE
// ============================================================================

class _CameraLiveBadge extends StatelessWidget {
  final bool active;
  final bool detected;

  const _CameraLiveBadge({required this.active, required this.detected});

  @override
  Widget build(BuildContext context) {
    final color = detected
        ? const Color(0xFF65D0A2)
        : active
        ? const Color(0xFFE5ECE7)
        : const Color(0xFFCFD8D1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xD90F1712),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            detected
                ? 'HAND'
                : active
                ? 'LIVE'
                : 'READY',
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// LANDMARK PAINTER
// ============================================================================

class _LandmarkPainter extends CustomPainter {
  static const Color _rosePink = Color(0xFFC64D79);

  const _LandmarkPainter({
    required this.landmarks,
    required this.previewSize,
    required this.sensorOrientation,
    required this.lensDirection,
  });

  final List<Offset>? landmarks;
  final Size previewSize;
  final int sensorOrientation;
  final CameraLensDirection lensDirection;

  static const List<List<int>> connections = [
    // Thumb
    [0, 1],
    [1, 2],
    [2, 3],
    [3, 4],

    // Index
    [0, 5],
    [5, 6],
    [6, 7],
    [7, 8],

    // Middle
    [5, 9],
    [9, 10],
    [10, 11],
    [11, 12],

    // Ring
    [9, 13],
    [13, 14],
    [14, 15],
    [15, 16],

    // Little
    [13, 17],
    [17, 18],
    [18, 19],
    [19, 20],

    // Palm
    [0, 17],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks == null || landmarks!.length < 21 || size.isEmpty) {
      return;
    }

    /*
     * IMPORTANT:
     *
     * The coordinate transform below follows the same model used by the
     * camera package's CameraPreview rather than applying a separate
     * crop/rotation calculation.
     *
     * This keeps the skeleton aligned with the actual hand.
     */

    final scale = size.width / previewSize.height;

    if (!scale.isFinite || scale <= 0) {
      return;
    }

    final center = Offset(size.width / 2, size.height / 2);

    canvas.save();

    canvas.translate(center.dx, center.dy);

    canvas.rotate(sensorOrientation * pi / 180);

    if (lensDirection == CameraLensDirection.front) {
      canvas.scale(-1, 1);
      canvas.rotate(pi);
    }

    canvas.scale(scale);

    final logicalWidth = previewSize.width;

    final logicalHeight = previewSize.height;

    Offset toCanvas(Offset normalized) {
      return Offset(
        (normalized.dx - 0.5) * logicalWidth,
        (normalized.dy - 0.5) * logicalHeight,
      );
    }

    final points = landmarks!.take(21).map(toCanvas).toList();

    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = double.negativeInfinity;
    var maxY = double.negativeInfinity;
    for (final point in points) {
      minX = min(minX, point.dx);
      minY = min(minY, point.dy);
      maxX = max(maxX, point.dx);
      maxY = max(maxY, point.dy);
    }
    final handSize = max(maxX - minX, maxY - minY) * scale;
    final lineWidth = (handSize * 0.012).clamp(2.0, 4.2) / scale;
    final radius = (handSize * 0.023).clamp(3.5, 7.5) / scale;
    final innerRadius = radius * 0.58;

    // Scale the overlay marks with the detected hand's on-screen size.
    final glowPaint = Paint()
      ..color = _rosePink.withValues(alpha: 0.24)
      ..strokeWidth = lineWidth * 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    // Main skeleton.
    final linePaint = Paint()
      ..color = _rosePink
      ..strokeWidth = lineWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    // White outer point.
    final ringPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Green inner point.
    final pointPaint = Paint()
      ..color = _rosePink
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // -------------------------------------------------------------------------
    // CONNECTIONS
    // -------------------------------------------------------------------------

    for (final connection in connections) {
      final start = points[connection[0]];

      final end = points[connection[1]];

      canvas.drawLine(start, end, glowPaint);

      canvas.drawLine(start, end, linePaint);
    }

    // -------------------------------------------------------------------------
    // POINTS
    // -------------------------------------------------------------------------

    for (final point in points) {
      canvas.drawCircle(point, radius, ringPaint);

      canvas.drawCircle(point, innerRadius, pointPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LandmarkPainter oldDelegate) {
    return oldDelegate.landmarks != landmarks ||
        oldDelegate.previewSize != previewSize ||
        oldDelegate.sensorOrientation != sensorOrientation ||
        oldDelegate.lensDirection != lensDirection;
  }
}

// ============================================================================
// CAMERA CORNERS
// ============================================================================

class _ScannerCorners extends StatelessWidget {
  const _ScannerCorners();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: CustomPaint(painter: _CornerPainter(), child: SizedBox.expand()),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final frame = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.shortestSide * 0.62,
      height: size.shortestSide * 0.62,
    );

    const length = 22.0;

    void corner(Offset p, Offset x, Offset y) {
      canvas.drawLine(p, p + x, paint);

      canvas.drawLine(p, p + y, paint);
    }

    corner(frame.topLeft, const Offset(length, 0), const Offset(0, length));

    corner(frame.topRight, const Offset(-length, 0), const Offset(0, length));

    corner(frame.bottomLeft, const Offset(length, 0), const Offset(0, -length));

    corner(
      frame.bottomRight,
      const Offset(-length, 0),
      const Offset(0, -length),
    );
  }

  @override
  bool shouldRepaint(covariant _CornerPainter oldDelegate) {
    return false;
  }
}

// ============================================================================
// DETECTION ERROR
// ============================================================================

class _DetectionError extends StatelessWidget {
  const _DetectionError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        'MediaPipe: $message',
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
  }
}
