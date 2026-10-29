import 'package:flutter/material.dart';
import 'package:flutter_litert/flutter_litert.dart';

class AIModel {
  String modelPath = 'assets/ai_models/edge.tflite';
  Interpreter? _interpreter;
  // bool _isBusy = false;

  Future<void> init() async {
    try {
      _interpreter = await Interpreter.fromAsset(modelPath);
      // print("AI model initialized successfully.");
      // printModelTensorInfo();
    } catch (e) {
      debugPrint('Error initializing AI model: $e');
    }
  }

  Future<List> run(List inputTensor, List outputTensor) async {
    _interpreter!.run(inputTensor, outputTensor);
    return outputTensor;
  }

  Future<void> _printModelTensorInfo() async {
    //Only for debug
    try {
      _interpreter!.allocateTensors();
      void printTensors(String label, List<Tensor> tensors) {
        print('$label (${tensors.length}):');

        for (var i = 0; i < tensors.length; i++) {
          final tensor = tensors[i];
          final quant = tensor.params;

          print(
            '  [$i] name=${tensor.name}, '
            'shape=${tensor.shape}, '
            'type=${tensor.type}, '
            'elements=${tensor.numElements()}, '
            'bytes=${tensor.numBytes()}, '
            'quantization=(scale=${quant.scale}, '
            'zeroPoint=${quant.zeroPoint})',
          );
        }
      }

      printTensors('Inputs', _interpreter!.getInputTensors());
      printTensors('Outputs', _interpreter!.getOutputTensors());
    } finally {
      _interpreter!.close();
    }
  }
}
