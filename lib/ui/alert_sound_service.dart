import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Native zero-dependency sound & haptic alert controller for DTC faults.
/// Uses Flutter's built-in SystemSound and HapticFeedback so no external
/// audio plugin conflicts can break Android builds.
class AlertSoundService {
  AlertSoundService._();

  static final AlertSoundService instance = AlertSoundService._();

  static const String _enabledPrefKey = 'shamtur_sound_alerts_enabled';

  final ValueNotifier<bool> enabled = ValueNotifier<bool>(true);
  final ValueNotifier<bool> alarmActive = ValueNotifier<bool>(false);
  final ValueNotifier<bool> snoozed = ValueNotifier<bool>(false);

  Timer? _repeatTimer;
  Timer? _snoozeTimer;
  String _activeReason = '';

  String get activeReason => _activeReason;

  Future<void> loadPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      enabled.value = prefs.getBool(_enabledPrefKey) ?? true;
    } catch (_) {}
  }

  Future<void> setEnabled(bool value) async {
    enabled.value = value;
    if (!value) {
      stopAlarm();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledPrefKey, value);
    } catch (_) {}
  }

  /// Starts a repeating alert sound + vibration when a fault code is present.
  void startFaultAlarm({required int faultCount}) {
    _activeReason = 'DTC ($faultCount)';
    _snoozeTimer?.cancel();
    snoozed.value = false;
    if (!enabled.value) {
      alarmActive.value = false;
      return;
    }
    alarmActive.value = true;
    _repeatTimer?.cancel();
    _emitAlertPulse();
    _repeatTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => _emitAlertPulse(),
    );
  }

  /// Temporarily pauses the repeating alert while the technician works.
  void snoozeAlarm({Duration duration = const Duration(seconds: 60)}) {
    if (!alarmActive.value) return;
    _repeatTimer?.cancel();
    _repeatTimer = null;
    snoozed.value = true;
    _snoozeTimer?.cancel();
    _snoozeTimer = Timer(duration, () {
      snoozed.value = false;
      if (alarmActive.value && enabled.value) {
        _emitAlertPulse();
        _repeatTimer = Timer.periodic(
          const Duration(seconds: 4),
          (_) => _emitAlertPulse(),
        );
      }
    });
  }

  /// Immediately stops any active fault alert.
  void stopAlarm() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
    _snoozeTimer?.cancel();
    _snoozeTimer = null;
    alarmActive.value = false;
    snoozed.value = false;
    _activeReason = '';
  }

  /// Plays a single confirmation tone/haptic when faults are cleared/resolved.
  Future<void> playResolvedChime() async {
    stopAlarm();
    if (!enabled.value) return;
    try {
      await SystemSound.play(SystemSoundType.click);
      await HapticFeedback.lightImpact();
      await Future<void>.delayed(const Duration(milliseconds: 140));
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  /// Plays one alert tone so the user can test sound alerts in Settings.
  Future<void> playTestTone() async {
    await _emitAlertPulse(force: true);
  }

  Future<void> _emitAlertPulse({bool force = false}) async {
    if (!force && (!enabled.value || !alarmActive.value || snoozed.value)) {
      return;
    }
    try {
      await SystemSound.play(SystemSoundType.alert);
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }
}
