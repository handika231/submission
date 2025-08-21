import 'dart:developer';
import 'dart:io';
import 'dart:isolate';

import 'package:camera/camera.dart';
import 'package:image/image.dart' as image_lib;
import 'package:submission_ml/state/classification_state.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../model/inference_model.dart';
import '../utils/image_utils.dart';

class IsolateInference {
  static const String _debugName = "TFLITE_INFERENCE";
  final ReceivePort _receivePort = ReceivePort();
  late Isolate _isolate;
  late SendPort _sendPort;
  SendPort get sendPort => _sendPort;

  Future<void> start() async {
    _isolate = await Isolate.spawn<SendPort>(
      entryPoint,
      _receivePort.sendPort,
      debugName: _debugName,
    );
    _sendPort = await _receivePort.first;
  }

  static void entryPoint(SendPort sendPort) async {
    final port = ReceivePort();
    sendPort.send(port.sendPort);

    await for (final InferenceModel isolateModel in port) {
      final cameraImage = isolateModel.cameraImage;
      final inputShape = isolateModel.inputShape;
      List<List<List<num>>> imageMatrix = [];
      if (cameraImage != null) {
        imageMatrix = await _imagePreProcessing(
          inputShape: inputShape,
          cameraImage: cameraImage,
        );
      } else {
        imageMatrix = await _imagePreProcessing(
          inputShape: inputShape,
          imagePath: isolateModel.imagePath,
        );
        log('Image processed from path: ${isolateModel.imagePath}');
      }

      final input = [imageMatrix];
      final output = [List<int>.filled(isolateModel.outputShape[1], 0)];
      final address = isolateModel.interpreterAddress;

      final result = _runInference(input, output, address);

      int maxScore = result.reduce((a, b) => a + b);
      final keys = isolateModel.labels;
      final values = result
          .map((e) => e.toDouble() / maxScore.toDouble())
          .toList();

      var classification = Map.fromIterables(keys, values);
      classification.removeWhere((key, value) => value == 0);

      isolateModel.responsePort.send(classification);

      //  take the top 1 classification result
      final topResult = classification.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      if (topResult.isNotEmpty) {
        classificationState.updateValue((value) {
          return {topResult.first.key: topResult.first.value};
        });

        log(
          'Top classification: ${topResult.first.key} with score: ${(topResult.first.value * 100).toStringAsFixed(2)}%',
        );
      }
    }
  }

  Future<void> close() async {
    _isolate.kill();
    _receivePort.close();
  }

  static Future<List<List<List<num>>>> _imagePreProcessing({
    CameraImage? cameraImage,
    XFile? imagePath,
    required List<int> inputShape,
  }) async {
    image_lib.Image? img;
    if (cameraImage != null) {
      img = ImageUtils.convertCameraImage(cameraImage);
    } else {
      img = await image_lib.decodeImageFile(imagePath!.path);
    }

    image_lib.Image imageInput = image_lib.copyResize(
      img!,
      width: inputShape[1],
      height: inputShape[2],
    );

    if (Platform.isAndroid) {
      imageInput = image_lib.copyRotate(imageInput, angle: 90);
    }

    final imageMatrix = List.generate(
      imageInput.height,
      (y) => List.generate(imageInput.width, (x) {
        final pixel = imageInput.getPixel(x, y);
        return [pixel.r, pixel.g, pixel.b];
      }),
    );
    return imageMatrix;
  }

  static List<int> _runInference(
    List<List<List<List<num>>>> input,
    List<List<int>> output,
    int interpreterAddress,
  ) {
    Interpreter interpreter = Interpreter.fromAddress(interpreterAddress);
    interpreter.run(input, output);
    // Get first output tensor
    final result = output.first;
    return result;
  }
}
