import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/detection_result.dart';

class HistoryRecord {
  final int id;
  final String imagePath;
  final DateTime createdAt;
  final int total;
  final int inferenceMs;
  final Map<String, int> counts;
  final List<Map<String, dynamic>> details;

  const HistoryRecord({
    required this.id,
    required this.imagePath,
    required this.createdAt,
    required this.total,
    required this.inferenceMs,
    required this.counts,
    required this.details,
  });

  factory HistoryRecord.fromMap(Map<String, Object?> m) => HistoryRecord(
        id: m['id'] as int,
        imagePath: m['image_path'] as String,
        createdAt: DateTime.parse(m['created_at'] as String),
        total: m['total'] as int,
        inferenceMs: m['inference_ms'] as int,
        counts: Map<String, int>.from(jsonDecode(m['counts'] as String)),
        details: List<Map<String, dynamic>>.from(
            (jsonDecode(m['details'] as String) as List)
                .map((e) => Map<String, dynamic>.from(e))),
      );
}

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  /// Naik setiap ada perubahan data, supaya layar lain bisa refresh.
  final ValueNotifier<int> changes = ValueNotifier(0);
  Database? _db;

  Future<Database> _open() async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, 'wastevision.db'),
      version: 1,
      onCreate: (db, v) => db.execute('''
        CREATE TABLE history(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          image_path TEXT NOT NULL,
          created_at TEXT NOT NULL,
          total INTEGER NOT NULL,
          inference_ms INTEGER NOT NULL,
          counts TEXT NOT NULL,
          details TEXT NOT NULL
        )'''),
    );
    return _db!;
  }

  Future<int> save(File image, DetectionOutput out) async {
    final db = await _open();

    // Salin gambar ke penyimpanan aplikasi supaya tidak hilang
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'history_images'));
    await dir.create(recursive: true);
    final name =
        '${DateTime.now().millisecondsSinceEpoch}${p.extension(image.path)}';
    final saved = await image.copy(p.join(dir.path, name));

    final counts = <String, int>{};
    for (final r in out.results) {
      counts[r.label] = (counts[r.label] ?? 0) + 1;
    }
    final details = out.results
        .map((r) => {'label': r.label, 'confidence': r.confidence})
        .toList();

    final id = await db.insert('history', {
      'image_path': saved.path,
      'created_at': DateTime.now().toIso8601String(),
      'total': out.results.length,
      'inference_ms': out.inferenceMs,
      'counts': jsonEncode(counts),
      'details': jsonEncode(details),
    });
    changes.value++;
    return id;
  }

  Future<List<HistoryRecord>> getAll() async {
    final db = await _open();
    final rows = await db.query('history', orderBy: 'id DESC');
    return rows.map(HistoryRecord.fromMap).toList();
  }

  Future<void> delete(HistoryRecord r) async {
    final db = await _open();
    await db.delete('history', where: 'id = ?', whereArgs: [r.id]);
    final f = File(r.imagePath);
    if (await f.exists()) await f.delete();
    changes.value++;
  }

  Future<void> clearAll() async {
    final all = await getAll();
    final db = await _open();
    await db.delete('history');
    for (final r in all) {
      final f = File(r.imagePath);
      if (await f.exists()) await f.delete();
    }
    changes.value++;
  }

  /// Total objek per kelas dari seluruh riwayat (untuk dashboard dan analitik)
  Future<Map<String, int>> totalsByLabel() async {
    final totals = <String, int>{};
    for (final r in await getAll()) {
      r.counts.forEach((k, v) => totals[k] = (totals[k] ?? 0) + v);
    }
    return totals;
  }
}