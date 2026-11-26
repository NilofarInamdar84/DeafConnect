import 'dart:js_interop';

@JS('deafConnectWebCamera')
external _WebCameraApi? get _api;

extension type _WebCameraApi._(JSObject _) implements JSObject {
  // ============================================================
  // CAMERA
  // ============================================================

  // web_camera.js start() does NOT require a parameter.
  external JSPromise<JSBoolean> start();

  external void stop();

  external void hide();

  external JSPromise<JSBoolean> switchCamera();

  external void setViewRect(
    double left,
    double top,
    double width,
    double height,
  );

  // ============================================================
  // SIGN DATA COLLECTION
  // ============================================================

  // JavaScript function:
  // startHelloCollection(label, target)
  external void startHelloCollection(String label, int target);

  external void stopHelloCollection();

  external int getSampleCount();

  external int getTargetSamples();

  external bool isCollecting();

  external String? getLastLabel();

  external JSArray<JSNumber>? getLatestFeatures();
}

/// Starts the MediaPipe overlay.
///
/// The actual Flutter CameraPreview must already exist before
/// web_camera.js can find it.
Future<bool> startWebCamera({bool front = true}) async {
  final api = _api;

  if (api == null) {
    return false;
  }

  try {
    final result = await api.start().toDart;
    return result.toDart;
  } catch (e) {
    return false;
  }
}

void stopWebCamera() {
  _api?.stop();
}

void hideWebCamera() {
  _api?.hide();
}

Future<bool> switchWebCamera() async {
  final api = _api;

  if (api == null) {
    return false;
  }

  try {
    final result = await api.switchCamera().toDart;
    return result.toDart;
  } catch (e) {
    return false;
  }
}

void setWebCameraRect(double left, double top, double width, double height) {
  _api?.setViewRect(left, top, width, height);
}

// ============================================================
// SIGN COLLECTION WRAPPER
// ============================================================

void startHelloCollection({String label = 'HELLO', int target = 100}) {
  _api?.startHelloCollection(label, target);
}

void stopHelloCollection() {
  _api?.stopHelloCollection();
}

int webSampleCount() {
  return _api?.getSampleCount() ?? 0;
}

int webTargetSamples() {
  return _api?.getTargetSamples() ?? 0;
}

bool webIsCollecting() {
  return _api?.isCollecting() ?? false;
}

String? webLastLabel() {
  return _api?.getLastLabel();
}

List<double>? webLatestFeatures() {
  final features = _api?.getLatestFeatures();

  if (features == null) {
    return null;
  }

  return features.toDart.map((value) => value.toDartDouble).toList();
}
