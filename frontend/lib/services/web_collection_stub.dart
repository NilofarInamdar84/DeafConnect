/// Non-web no-ops so the scanner screen compiles on Android/iOS.
Future<bool> startWebCamera({bool front = true}) async => false;
void stopWebCamera() {}
void hideWebCamera() {}
Future<bool> switchWebCamera() async => false;
void setWebCameraRect(double l, double t, double w, double h) {}
void startHelloCollection({String label = 'HELLO', int target = 100}) {}
void stopHelloCollection() {}
int webSampleCount() => 0;
int webTargetSamples() => 0;
bool webIsCollecting() => false;
String? webLastLabel() => null;
List<double>? webLatestFeatures() => null;
