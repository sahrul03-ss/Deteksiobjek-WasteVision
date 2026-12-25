import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../services/database_service.dart';
import '../widgets/statistic_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const _labels = <String>[
    'BIODEGRADABLE',
    'CARDBOARD',
    'GLASS',
    'METAL',
    'PAPER',
    'PLASTIC',
  ];

  static const _colors = <Color>[
    Color(0xFF8D6E63), // BIODEGRADABLE
    Color(0xFFFFA000), // CARDBOARD
    Color(0xFF00ACC1), // GLASS
    Color(0xFF757575), // METAL
    Color(0xFF3949AB), // PAPER
    Color(0xFFE53935), // PLASTIC
  ];

  static const _icons = <IconData>[
    Icons.eco,
    Icons.inventory_2,
    Icons.wine_bar,
    Icons.hardware,
    Icons.description,
    Icons.recycling,
  ];

  String _fmt(DateTime d) {
    String t(int n) => n.toString().padLeft(2, '0');
    return '${t(d.day)}/${t(d.month)}/${d.year} ${t(d.hour)}:${t(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService.instance;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('WasteVision AI')),
      body: ValueListenableBuilder<int>(
        valueListenable: db.changes,
        builder: (_, _, _) => FutureBuilder<List<HistoryRecord>>(
          future: db.getAll(),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text('Error: ${snap.error}'));
            }
            final items = snap.data ?? [];
            final totals = <String, int>{};
            var totalObjects = 0;
            for (final r in items) {
              totalObjects += r.total;
              r.counts.forEach((k, v) => totals[k] = (totals[k] ?? 0) + v);
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  elevation: 0,
                  color: cs.primaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total objek terdeteksi',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$totalObjects',
                                style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${items.length}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'gambar diproses',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Statistik per kategori',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 2.2,
                  children: [
                    for (var i = 0; i < _labels.length; i++)
                      StatisticCard(
                        label: _labels[i],
                        value: totals[_labels[i]] ?? 0,
                        color: _colors[i],
                        icon: _icons[i],
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Deteksi terakhir',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Belum ada data. Mulai dari tab Kamera, lalu simpan hasilnya.',
                      ),
                    ),
                  )
                else
                  ...items.take(3).map(
                        (r) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(r.imagePath),
                              width: 52,
                              height: 52,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const SizedBox(
                                width: 52,
                                height: 52,
                                child: Icon(Icons.broken_image),
                              ),
                            ),
                          ),
                          title: Text('${r.total} objek terdeteksi'),
                          subtitle: Text(_fmt(r.createdAt)),
                        ),
                      ),
              ],
            );
          },
        ),
      ),
    );
  }
}