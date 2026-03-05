import 'package:flutter/widgets.dart';
import 'package:logic_shift_mvp/app.dart';

export 'package:logic_shift_mvp/app.dart' show LogicShiftApp;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LogicShiftApp());
}
