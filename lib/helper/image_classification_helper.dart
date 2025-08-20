import 'dart:developer';
import 'dart:isolate';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../model/inference_model.dart';
import 'isolate_inference.dart';

class ImageClassificationHelper {
  final _modelPath = 'assets/model.tflite';
  final _labelsPath = 'assets/labels.txt';
  late final Interpreter interpreter;
  late final List<String> labels;
  late Tensor inputTensor;
  late Tensor outputTensor;

  late final IsolateInference isolateInference;

  factory ImageClassificationHelper() => instance;

  static final ImageClassificationHelper instance =
      ImageClassificationHelper._();
  ImageClassificationHelper._();

  Future<void> _loadModel() async {
    try {
      final options = InterpreterOptions()
        ..useNnApiForAndroid = true
        ..useMetalDelegateForIOS = true;
      interpreter = await Interpreter.fromAsset(_modelPath, options: options);
      inputTensor = interpreter.getInputTensors().first;
      outputTensor = interpreter.getOutputTensors().first;

      log('Interpreter loaded successfully');
    } catch (e) {
      log('Error loading model: $e');
      rethrow;
    }
  }

  Future<void> _loadLabels() async {
    try {
      final labelTxt = await rootBundle.loadString(_labelsPath);
      labels = labelTxt.split('\n');
      log('Labels loaded successfully');
    } catch (e) {
      log('Error loading labels: $e');
      rethrow;
    }
  }

  Future<void> initHelper() async {
    await _loadLabels();
    await _loadModel();
    isolateInference = IsolateInference();
    await isolateInference.start();
  }

  Future<Map<String, double>> inferenceCameraFrame({
    CameraImage? cameraImage,
    XFile? imageFile,
  }) async {
    final isolateModel = InferenceModel(
      interpreterAddress: interpreter.address,
      labels: labels,
      inputShape: inputTensor.shape,
      outputShape: outputTensor.shape,
      cameraImage: cameraImage,
      imagePath: imageFile,
    );

    ReceivePort responsePort = ReceivePort();
    isolateInference.sendPort.send(
      isolateModel..responsePort = responsePort.sendPort,
    );
    var results = await responsePort.first;
    return results;
  }

  Future<void> close() async {
    await isolateInference.close();
    interpreter.close();
  }
}
