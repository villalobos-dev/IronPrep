import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// Flutter runs this before every test file. A new database reads its
/// exercises from the assets, and that needs the binding.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await testMain();
}
