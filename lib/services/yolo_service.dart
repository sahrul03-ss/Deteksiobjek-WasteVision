import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../models/detection_result.dart';

class YoloService {
  YoloService._();
  static final YoloService instance = YoloService._();

  static const int inputSize = 640;

  Interpreter? _interpreter;
  List<String> _labels = [];
  List<int> _outShape = [];
  bool _channelsFirst = true; // output [1, 10, 8400] -> true
  bool _inputChannelsFirst = false; // input [1, 3, 640, 640] -> true
  int _numAttrs = 0;
  int _numBoxes = 0;

  bool get isLoaded => _interpreter != null;

  Future<void> load() async {
    if (isLoaded) return;

    final text = await rootBundle.loadString('assets/labels/classes.txt');
    _labels = text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    _interpreter =
        await Interpreter.fromAsset('assets/models/waste_model.tflite');

    final inShape = _interpreter!.getInputTensor(0).shape;
    _inputChannelsFirst = inShape[1] == 3;
    _outShape = _interpreter!.getOutputTensor(0).shape;
    _channelsFirst = _outShape[1] < _outShape[2];
    _numAttrs = _channelsFirst ? _outShape[1] : _outShape[2];
    _numBoxes = _channelsFirst ? _outShape[2] : _outShape[1];

    debugPrint('YOLO input shape : $inShape');
    debugPrint('YOLO output shape: $_outShape');
    debugPrint('Jumlah label     : ${_labels.length}');
  }

  Future<DetectionOutput> detect(
    File file, {
    double confThreshold = 0.25,
    double iouThreshold = 0.45,
  }) async {
    if (!isLoaded) await load();
    final sw = Stopwatch()..start();

    // 1. Decode gambar dan koreksi orientasi EXIF
    var image = img.decodeImage(await file.readAsBytes());
    if (image == null) throw Exception('Gambar tidak bisa dibaca');
    image = img.bakeOrientation(image);
    final origW = image.width, origH = image.height;

    // 2. Letterbox ke 640x640 (sama seperti saat training)
    final scale = min(inputSize / origW, inputSize / origH);
    final nw = (origW * scale).round();
    final nh = (origH * scale).round();
    final padX = (inputSize - nw) ~/ 2;
    final padY = (inputSize - nh) ~/ 2;
    final resized = img.copyResize(image, width: nw, height: nh);

    final input = Float32List(inputSize * inputSize * 3);
    input.fillRange(0, input.length, 114 / 255.0);
    const plane = inputSize * inputSize;
    for (int y = 0; y < nh; y++) {
      for (int x = 0; x < nw; x++) {
        final p = resized.getPixel(x, y);
        final pos = (y + padY) * inputSize + (x + padX);
        final r = p.r / 255.0, g = p.g / 255.0, b = p.b / 255.0;
        if (_inputChannelsFirst) {
          input[pos] = r;
          input[plane + pos] = g;
          input[2 * plane + pos] = b;
        } else {
          input[pos * 3] = r;
          input[pos * 3 + 1] = g;
          input[pos * 3 + 2] = b;
        }
      }
    }

    // 3. Inferensi
    final output = List.generate(
      _outShape[0],
      (_) => List.generate(_outShape[1], (_) => List.filled(_outShape[2], 0.0)),
    );
    final shape = _inputChannelsFirst
        ? [1, 3, inputSize, inputSize]
        : [1, inputSize, inputSize, 3];
    _interpreter!.run(input.reshape(shape), output);

    // 4. Baca output
    double at(int attr, int i) =>
        _channelsFirst ? output[0][attr][i] : output[0][i][attr];

    final numClasses = _numAttrs - 4;
    final cands = <List<double>>[]; // [cx, cy, w, h, score, classId]
    for (int i = 0; i < _numBoxes; i++) {
      double best = 0;
      int bestCls = 0;
      for (int c = 0; c < numClasses; c++) {
        final s = at(4 + c, i);
        if (s > best) {
          best = s;
          bestCls = c;
        }
      }
      if (best >= confThreshold) {
        cands.add([at(0, i), at(1, i), at(2, i), at(3, i), best, bestCls.toDouble()]);
      }
    }

    // Koordinat bisa ternormalisasi (0-1) atau piksel (0-640)
    final normalized = cands.every((c) => c[0] <= 2 && c[1] <= 2);
    final mul = normalized ? inputSize.toDouble() : 1.0;

    final boxes = <DetectionResult>[];
    for (final c in cands) {
      final cx = c[0] * mul, cy = c[1] * mul, w = c[2] * mul, h = c[3] * mul;
      double l = (cx - w / 2 - padX) / scale;
      double t = (cy - h / 2 - padY) / scale;
      double r = (cx + w / 2 - padX) / scale;
      double b = (cy + h / 2 - padY) / scale;
      l = l.clamp(0, origW.toDouble());
      r = r.clamp(0, origW.toDouble());
      t = t.clamp(0, origH.toDouble());
      b = b.clamp(0, origH.toDouble());
      final id = c[5].toInt();
      boxes.add(DetectionResult(
        classId: id,
        label: id < _labels.length ? _labels[id] : 'class_$id',
        confidence: c[4],
        left: l, top: t, right: r, bottom: b,
      ));
    }

    final results = _nms(boxes, iouThreshold);
    sw.stop();
    return DetectionOutput(
      results: results,
      imageWidth: origW,
      imageHeight: origH,
      inferenceMs: sw.elapsedMilliseconds,
    );
  }

  // NMS per kelas
  List<DetectionResult> _nms(List<DetectionResult> boxes, double iouThr) {
    boxes.sort((a, b) => b.confidence.compareTo(a.confidence));
    final keep = <DetectionResult>[];
    for (final b in boxes) {
      bool ok = true;
      for (final k in keep) {
        if (k.classId == b.classId && _iou(k, b) > iouThr) {
          ok = false;
          break;
        }
      }
      if (ok) keep.add(b);
    }
    return keep;
  }

  double _iou(DetectionResult a, DetectionResult b) {
    final l = max(a.left, b.left), t = max(a.top, b.top);
    final r = min(a.right, b.right), bt = min(a.bottom, b.bottom);
    final inter = max(0.0, r - l) * max(0.0, bt - t);
    final union = a.width * a.height + b.width * b.height - inter;
    return union <= 0 ? 0 : inter / union;
  }
}