import 'dart:async';

import 'package:flutter/material.dart';

import 'app/whileaway_app.dart';
import 'state/app_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController();
  runApp(WhileAwayApp(controller: controller));
  unawaited(controller.initialize());
}
