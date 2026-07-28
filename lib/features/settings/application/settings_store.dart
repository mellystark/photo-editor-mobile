import 'package:shared_preferences/shared_preferences.dart';

import '../../export/domain/export_models.dart';

class SettingsStore {
  const SettingsStore();

  static const String onboardingKey = 'onboarding_completed';
  static const String qualityKey = 'export_quality';
  static const String formatKey = 'export_format';
  static const String hapticKey = 'haptic_enabled';
  static const String preserveDateKey = 'preserve_capture_date';
  static const String removeLocationKey = 'remove_location_metadata';

  Future<bool> isOnboardingCompleted() async {
    return (await SharedPreferences.getInstance()).getBool(onboardingKey) ??
        false;
  }

  Future<void> setOnboardingCompleted(bool value) async {
    await (await SharedPreferences.getInstance()).setBool(onboardingKey, value);
  }

  Future<ExportQuality> quality() async {
    final String? value = (await SharedPreferences.getInstance()).getString(
      qualityKey,
    );
    return ExportQuality.values.firstWhere(
      (item) => item.name == value,
      orElse: () => ExportQuality.high,
    );
  }

  Future<ExportFormat> format() async {
    final String? value = (await SharedPreferences.getInstance()).getString(
      formatKey,
    );
    return ExportFormat.values.firstWhere(
      (item) => item.name == value,
      orElse: () => ExportFormat.jpeg,
    );
  }

  Future<bool> preserveCaptureDate() async {
    return (await SharedPreferences.getInstance()).getBool(preserveDateKey) ??
        true;
  }

  Future<bool> removeLocationMetadata() async {
    return (await SharedPreferences.getInstance()).getBool(removeLocationKey) ??
        true;
  }
}
