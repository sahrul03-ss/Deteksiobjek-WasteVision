import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/detection_result.dart';
import '../services/database_service.dart';
import '../services/settings_service.dart';
import '../services/yolo_service.dart';

class DetectionScreen extends StatefulWidget {
  final File? initialImage;
  const DetectionScreen({super.key, this.initialImage});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  final _picker = ImagePicker();
  File? _file;
  DetectionOutput? _output;
  bool _loading = false;
  bool _saved = false;
  String? _error;
  double _conf = SettingsService.instance.confidence.value;

  static const _colors = <Color>[
    Color(0xFF8D6E63),
    Color(0xFFFFA000),
    Color(0xFF00ACC1),
    Color(0xFF757575),
    Color(0xFF3949AB),
    Color(0xFFE53935),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialImage != null) {
      _file = widget.initialImage;
      WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    }
  }

  Future<void> _pickFromGallery() async {
    final x = await _picker.pickImage(source: ImageSource.gallery);
    if (x == null) return;
    setState(() {
      _file = File(x.path);
      _output = null;
    });
    await _run();
  }

  Future<void> _run() async {
    if (_file == null) return;
    setState(() {
      _loading = true;
      _error = null;
      _saved = false;
    });
    // beri waktu UI menggambar loading sebelum proses berat dimulai
    await Future.delayed(const Duration(milliseconds: 80));
    try {
      final out =
          await YoloService.instance.detect(_file!, confThreshold: _conf);
      if (!mounted) return;
      setState(() => _output = out);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (_file == null || _output == null || _saved) return;
    try {
      await DatabaseService.instance.save(_file!, _output!);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Gagal menyimpan: $e');
      return;
    }
    if (!mounted) return;
    setState(() {
      _saved = true;
      _error = null;
    });
  }

  Map<String, int> _counts() {
    final m = <String, int>{};
    for (final r in _output!.results) {
      m[r.label] = (m[r.label] ?? 0) + 1;
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final out = _output;
    return Scaffold(
      appBar: AppBar(title: const Text('Deteksi Gambar')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_file == null)
                Container(
                  height: 280,
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(child: Text('Belum ada gambar')),
                )
              else
                _buildImage(),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _loading ? null : _pickFromGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('Pilih dari galeri'),
              ),
              const SizedBox(height: 16),
              Text('Confidence threshold: ${(_conf * 100).round()}%'),
              Slider(
                value: _conf,
                min: 0.05,
                max: 0.9,
                divisions: 17,
                onChanged: (v) => setState(() => _conf = v),
                onChangeEnd: (_) => _run(),
              ),
              if (_error != null)
                Text('Error: $_error', style: TextStyle(color: cs.error)),
              if (out != null) ..._buildSummary(),
            ],
          ),
          if (_loading)
            Positioned.fill(
              child: Container(
                color: Colors.black38,
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
      bottomNavigationBar: out == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed:
                      (_saved || out.results.isEmpty || _loading) ? null : _save,
                  icon: Icon(_saved ? Icons.check : Icons.save),
                  label: Text(_saved
                      ? 'Tersimpan di riwayat'
                      : out.results.isEmpty
                          ? 'Tidak ada objek untuk disimpan'
                          : 'Simpan ke riwayat'),
                ),
              ),
            ),
    );
  }

  Widget _buildImage() {
    final out = _output;
    final maxH = MediaQuery.of(context).size.height * 0.45;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxH),
        child: Center(
          child: out == null
              ? Image.file(_file!, fit: BoxFit.contain)
              : AspectRatio(
                  aspectRatio: out.imageWidth / out.imageHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(_file!, fit: BoxFit.fill),
                      CustomPaint(painter: _BoxPainter(out, _colors)),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  List<Widget> _buildSummary() {
    final out = _output!;
    final counts = _counts();
    return [
      const SizedBox(height: 8),
      Text(
        '${out.results.length} objek terdeteksi  •  ${out.inferenceMs} ms',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: counts.entries
            .map((e) => Chip(label: Text('${e.key}: ${e.value}')))
            .toList(),
      ),
      const SizedBox(height: 8),
      ...out.results.map((r) => ListTile(
            dense: true,
            leading: CircleAvatar(
              radius: 8,
              backgroundColor: _colors[r.classId % _colors.length],
            ),
            title: Text(r.label),
            trailing: Text('${(r.confidence * 100).toStringAsFixed(1)}%'),
          )),
    ];
  }
}

class _BoxPainter extends CustomPainter {
  final DetectionOutput out;
  final List<Color> colors;
  _BoxPainter(this.out, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / out.imageWidth;
    final sy = size.height / out.imageHeight;
    for (final r in out.results) {
      final color = colors[r.classId % colors.length];
      final rect =
          Rect.fromLTRB(r.left * sx, r.top * sy, r.right * sx, r.bottom * sy);
      canvas.drawRect(
        rect,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: ' ${r.label} ${(r.confidence * 100).round()}% ',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            backgroundColor: Colors.black54,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas,
          Offset(rect.left, (rect.top - tp.height).clamp(0, size.height)));
    }
  }

  @override
  bool shouldRepaint(covariant _BoxPainter old) => old.out != out;
}