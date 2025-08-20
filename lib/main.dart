import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'application.dart';
import 'helper/image_classification_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final ImageClassificationHelper classifier = ImageClassificationHelper();
  await classifier.initHelper();
  runApp(const Application());
}
