import 'package:flutter_driver/driver_extension.dart';
import 'package:sa_flutter_app/main.dart' as app;

/// Starts the app with Flutter Driver enabled, so that tools can tap widgets
/// and take screenshots.
void main() {
  enableFlutterDriverExtension();
  app.main();
}
