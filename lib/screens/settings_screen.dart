import 'package:material_ui/material_ui.dart';
import '../services/database_service.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _wasteClasses = [
    'BIODEGRADABLE',
    'CARDBOARD',
    'GLASS',
    'METAL',
    'PAPER',
    'PLASTIC',
  ];

  Future<void> _clearHistory(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus semua riwayat?'),
        content: const Text('Semua hasil deteksi dan gambarnya akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await DatabaseService.instance.clearAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Riwayat dihapus')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = SettingsService.instance;
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Deteksi', style: tt.titleMedium),
          ValueListenableBuilder<double>(
            valueListenable: s.confidence,
            builder: (_, v, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text('Confidence threshold: ${(v * 100).round()}%'),
                Slider(
                  value: v,
                  min: 0.05,
                  max: 0.9,
                  divisions: 17,
                  onChanged: (x) => s.confidence.value = x,
                ),
                Text(
                  'Nilai kecil mendeteksi lebih banyak objek tetapi lebih banyak salah deteksi. '
                  'Karena recall model 0,43, nilai 15 sampai 25% disarankan.',
                  style: tt.bodySmall,
                ),
              ],
            ),
          ),
          const Divider(height: 32),
          Text('Informasi model AI', style: tt.titleMedium),
          const SizedBox(height: 8),
          const _Info('Arsitektur', 'YOLOv8n (3,1 juta parameter)'),
          const _Info('Format', 'TensorFlow Lite, 12,2 MB'),
          const _Info('Ukuran input', '640 x 640'),
          const _Info('Dataset', 'Mendeley + TACO (5.758 gambar)'),
          _Info('Kelas', _wasteClasses.join(', ')),
          const _Info('mAP50 (data test)', '0,462'),
          const _Info('Precision / Recall', '0,623 / 0,433'),
          const Divider(height: 32),
          Text('Data', style: tt.titleMedium),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _clearHistory(context),
            icon: const Icon(Icons.delete_sweep),
            label: const Text('Hapus semua riwayat'),
          ),
          const Divider(height: 32),
          Text('Tentang aplikasi', style: tt.titleMedium),
          const SizedBox(height: 8),
          const _Info('Nama', 'WasteVision AI'),
          const _Info('Versi', '1.0.0'),
          const _Info('Mata kuliah', 'Pengolahan Citra Digital (UAS)'),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final String label;
  final String value;
  const _Info(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}