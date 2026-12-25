import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../services/database_service.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  static const _labels = <String>[
    'BIODEGRADABLE',
    'CARDBOARD',
    'GLASS',
    'METAL',
    'PAPER',
    'PLASTIC',
  ];

  static const _shortLabels = <String>[
    'Bio',
    'Card',
    'Glass',
    'Metal',
    'Paper',
    'Plast',
  ];

  static const _colors = <Color>[
    Color(0xFF8D6E63), // BIODEGRADABLE
    Color(0xFFFFA000), // CARDBOARD
    Color(0xFF00ACC1), // GLASS
    Color(0xFF757575), // METAL
    Color(0xFF3949AB), // PAPER
    Color(0xFFE53935), // PLASTIC
  ];

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Analitik')),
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

            final totals = List<int>.filled(_labels.length, 0);
            for (final r in items) {
              r.counts.forEach((k, v) {
                final i = _labels.indexOf(k);
                if (i >= 0) totals[i] += v;
              });
            }
            final sum = totals.fold<int>(0, (a, b) => a + b);
            if (sum == 0) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Belum ada data untuk dianalisis. Simpan hasil deteksi dulu.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            // Total objek 7 hari terakhir
            final now = DateTime.now();
            final days = List.generate(
              7,
              (i) => DateTime(now.year, now.month, now.day - (6 - i)),
            );
            final perDay = List<int>.filled(7, 0);
            for (final r in items) {
              for (var i = 0; i < 7; i++) {
                final d = days[i];
                if (r.createdAt.year == d.year &&
                    r.createdAt.month == d.month &&
                    r.createdAt.day == d.day) {
                  perDay[i] += r.total;
                }
              }
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Jumlah sampah per kategori',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                SizedBox(height: 220, child: _categoryBar(totals)),
                const SizedBox(height: 24),
                Text(
                  'Persentase kategori',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                SizedBox(height: 220, child: _pie(totals, sum)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    for (var i = 0; i < _labels.length; i++)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(radius: 6, backgroundColor: _colors[i]),
                          const SizedBox(width: 4),
                          Text(
                            _labels[i],
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Total objek 7 hari terakhir',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                SizedBox(height: 200, child: _dayBar(perDay, days)),
              ],
            );
          },
        ),
      ),
    );
  }

  FlTitlesData _titles(String Function(int) bottom) => FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: true, reservedSize: 32),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            getTitlesWidget: (v, meta) => Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                bottom(v.toInt()),
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
        ),
      );

  Widget _categoryBar(List<int> totals) {
    final maxY = (totals.reduce((a, b) => a > b ? a : b)).toDouble() * 1.2;
    return BarChart(
      BarChartData(
        maxY: maxY < 5 ? 5 : maxY,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: _titles(
          (i) => i >= 0 && i < _shortLabels.length ? _shortLabels[i] : '',
        ),
        barGroups: [
          for (var i = 0; i < totals.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: totals[i].toDouble(),
                  color: _colors[i],
                  width: 22,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _pie(List<int> totals, int sum) {
    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 36,
        sections: [
          for (var i = 0; i < totals.length; i++)
            if (totals[i] > 0)
              PieChartSectionData(
                value: totals[i].toDouble(),
                color: _colors[i],
                radius: 60,
                title: '${(totals[i] * 100 / sum).round()}%',
                titleStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
        ],
      ),
    );
  }

  Widget _dayBar(List<int> perDay, List<DateTime> days) {
    final maxY = (perDay.reduce((a, b) => a > b ? a : b)).toDouble() * 1.2;
    return BarChart(
      BarChartData(
        maxY: maxY < 5 ? 5 : maxY,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: _titles(
          (i) => i >= 0 && i < 7 ? '${days[i].day}/${days[i].month}' : '',
        ),
        barGroups: [
          for (var i = 0; i < 7; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: perDay[i].toDouble(),
                  color: const Color(0xFF2E7D32),
                  width: 18,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }
}