import 'package:flutter/foundation.dart';

class SettingsService {
  SettingsService._();
  static final SettingsService instance = SettingsService._();

  /// Confidence threshold default (saran dari evaluasi: 0,15 sampai 0,25)
  final ValueNotifier<double> confidence = ValueNotifier(0.20);
}