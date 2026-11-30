import 'package:collabo/app/app.dart';
import 'package:collabo/app/di.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ColabApp(dependencies: AppDependencies.create()));
}
