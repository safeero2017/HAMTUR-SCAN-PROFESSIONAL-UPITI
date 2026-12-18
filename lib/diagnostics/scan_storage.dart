import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SavedDtcItem {
  const SavedDtcItem({
    required this.code,
    required this.pending,
    this.description,
  });

  final String code;
  final bool pending;
  final String? description;

  Map<String, dynamic> toJson() => {
        'code': code,
        'pending': pending,
        if (description != null) 'description': description,
      };

  factory SavedDtcItem.fromJson(Map<String, dynamic> json) => SavedDtcItem(
        code: (json['code'] ?? '').toString(),
        pending: json['pending'] == true,
        description: json['description']?.toString(),
      );
}

class ScanRecord {
  const ScanRecord({
    required this.id,
    required this.timestampIso,
    required this.isDemo,
    required this.adapterName,
    required this.protocol,
    required this.codes,
    this.vin,
    this.milOn,
    this.storedCount,
    this.liveSnapshot = const {},
  });

  final String id;
  final String timestampIso;
  final bool isDemo;
  final String adapterName;
  final String protocol;
  final String? vin;
  final bool? milOn;
  final int? storedCount;
  final List<SavedDtcItem> codes;
  final Map<String, String> liveSnapshot;

  DateTime? get timestamp => DateTime.tryParse(timestampIso);

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp_iso': timestampIso,
        'is_demo': isDemo,
        'adapter_name': adapterName,
        'protocol': protocol,
        if (vin != null) 'vin': vin,
        if (milOn != null) 'mil_on': milOn,
        if (storedCount != null) 'stored_count': storedCount,
        'codes': codes.map((c) => c.toJson()).toList(),
        'live_snapshot': liveSnapshot,
      };

  factory ScanRecord.fromJson(Map<String, dynamic> json) {
    final rawCodes = json['codes'];
    final codes = rawCodes is List
        ? rawCodes
            .whereType<Map>()
            .map((e) => SavedDtcItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <SavedDtcItem>[];
    final rawLive = json['live_snapshot'];
    final live = rawLive is Map
        ? rawLive.map((k, v) => MapEntry(k.toString(), v.toString()))
        : <String, String>{};

    return ScanRecord(
      id: (json['id'] ?? '').toString(),
      timestampIso: (json['timestamp_iso'] ?? '').toString(),
      isDemo: json['is_demo'] == true,
      adapterName: (json['adapter_name'] ?? '').toString(),
      protocol: (json['protocol'] ?? '').toString(),
      vin: json['vin']?.toString(),
      milOn: json['mil_on'] is bool ? json['mil_on'] as bool : null,
      storedCount: json['stored_count'] is num
          ? (json['stored_count'] as num).toInt()
          : null,
      codes: codes,
      liveSnapshot: live,
    );
  }

  String formatAsReportText({required String languageCode}) {
    final isAr = languageCode == 'ar';
    final isTr = languageCode == 'tr';
    final date = timestamp?.toLocal().toString().substring(0, 19) ?? timestampIso;
    final buffer = StringBuffer();
    buffer.writeln('SHAMTUR SCAN PROFESSIONAL');
    buffer.writeln(isAr
        ? 'تقرير فحص السيارة${isDemo ? " (تجريبي DEMO)" : ""}'
        : isTr
            ? 'Araç Teşhis Raporu${isDemo ? " (DEMO)" : ""}'
            : 'Vehicle Diagnostic Report${isDemo ? " (DEMO)" : ""}');
    buffer.writeln('------------------------------------');
    buffer.writeln('${isAr ? "التاريخ" : isTr ? "Tarih" : "Date"}: $date');
    buffer.writeln('${isAr ? "المحول" : isTr ? "Adaptör" : "Adapter"}: $adapterName');
    if (protocol.isNotEmpty) {
      buffer.writeln('${isAr ? "البروتوكول" : isTr ? "Protokol" : "Protocol"}: $protocol');
    }
    if (vin != null && vin!.isNotEmpty) {
      buffer.writeln('VIN: $vin');
    }
    if (milOn != null) {
      buffer.writeln(
        '${isAr ? "لمبة المحرك MIL" : isTr ? "Arıza Lambası MIL" : "Check Engine MIL"}: '
        '${milOn! ? (isAr ? "مضاءة" : isTr ? "Açık" : "ON") : (isAr ? "مطفأة" : isTr ? "Kapalı" : "OFF")}',
      );
    }
    buffer.writeln('');
    buffer.writeln(isAr
        ? 'رموز الأعطال (${codes.length}):'
        : isTr
            ? 'Arıza Kodları (${codes.length}):'
            : 'Trouble Codes (${codes.length}):');
    if (codes.isEmpty) {
      buffer.writeln(isAr
          ? '- لم يتم تسجيل رموز أعطال.'
          : isTr
              ? '- Arıza kodu bulunamadı.'
              : '- No trouble codes recorded.');
    } else {
      for (final item in codes) {
        final status = item.pending
            ? (isAr ? 'معلّق' : isTr ? 'Bekleyen' : 'Pending')
            : (isAr ? 'مخزن' : isTr ? 'Kayıtlı' : 'Stored');
        final desc = (item.description ?? '').trim();
        buffer.writeln('- ${item.code} [$status]${desc.isEmpty ? "" : ": $desc"}');
      }
    }
    if (liveSnapshot.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln(isAr
          ? 'لقطة البيانات الحية:'
          : isTr
              ? 'Canlı Veri Özeti:'
              : 'Live Data Snapshot:');
      for (final entry in liveSnapshot.entries) {
        buffer.writeln('- ${entry.key}: ${entry.value}');
      }
    }
    return buffer.toString().trim();
  }
}

class ScanStorage {
  ScanStorage._();

  static const String _storageKey = 'shamtur_scan_history_v1';
  static const int _maxRecords = 50;

  static Future<List<ScanRecord>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((item) => ScanRecord.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(ScanRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await loadAll();
    final updated = <ScanRecord>[
      record,
      ...existing.where((item) => item.id != record.id),
    ];
    final trimmed = updated.length > _maxRecords
        ? updated.sublist(0, _maxRecords)
        : updated;
    await prefs.setString(
      _storageKey,
      jsonEncode(trimmed.map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> deleteById(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await loadAll();
    final updated = existing.where((item) => item.id != id).toList();
    await prefs.setString(
      _storageKey,
      jsonEncode(updated.map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
