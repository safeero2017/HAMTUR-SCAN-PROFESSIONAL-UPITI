import 'package:flutter_test/flutter_test.dart';
import 'package:shamtur_scan_professional/diagnostics/dtc_dictionary.dart';
import 'package:shamtur_scan_professional/diagnostics/obd2_engine.dart';
import 'package:shamtur_scan_professional/diagnostics/scan_storage.dart';

void main() {
  group('OBD-II response decoder', () {
    test('parses a positive RPM response', () {
      final bytes = Obd2Decoder.parsePidResponse(
        '010C\r410C1AF8\r>',
        mode: 0x01,
        pid: 0x0C,
        expectedDataBytes: 2,
      );

      expect(bytes, [0x1A, 0xF8]);
      expect(Obd2Decoder.decodePidValue(0x0C, bytes!), 1726.0);
    });

    test('decodes coolant temperature', () {
      expect(Obd2Decoder.decodePidValue(0x05, [0x7B]), 83.0);
    });

    test('decodes throttle percentage', () {
      expect(
        Obd2Decoder.decodePidValue(0x11, [0x80]),
        closeTo(50.1960784, 0.0001),
      );
    });

    test('decodes control module voltage', () {
      expect(Obd2Decoder.decodePidValue(0x42, [0x37, 0x14]), closeTo(14.1, 0.01));
    });

    test('decodes stored DTC P0133 and ignores padding', () {
      final codes = Obd2Decoder.decodeTroubleCodes(
        '43 01 33 00 00',
        pending: false,
      );

      expect(codes, hasLength(1));
      expect(codes.single.code, 'P0133');
      expect(codes.single.pending, isFalse);
    });

    test('decodes pending DTC P0171', () {
      final codes = Obd2Decoder.decodeTroubleCodes(
        '47 01 71 00 00',
        pending: true,
      );

      expect(codes, hasLength(1));
      expect(codes.single.code, 'P0171');
      expect(codes.single.pending, isTrue);
    });

    test('decodes U, C, and B DTC prefixes', () {
      final codes = Obd2Decoder.decodeTroubleCodes(
        '43 C1 00 41 20 80 15',
        pending: false,
      );
      expect(codes.map((c) => c.code), ['U0100', 'C0120', 'B0015']);
    });

    test('decodes supported PID bit mask', () {
      final pids = Obd2Decoder.decodeSupportedPids(
        [0xBE, 0x3F, 0xA8, 0x13],
      );
      expect(pids, contains(1));
      expect(pids, contains(3));
      expect(pids, contains(4));
      expect(pids, contains(5));
      expect(pids, contains(6));
      expect(pids, contains(7));
      expect(pids, contains(32));
    });

    test('decodes monitor status (MIL ON and DTC count)', () {
      final status = Obd2Decoder.decodeMonitorStatus('41 01 83 07 65 04');
      expect(status, isNotNull);
      expect(status!.milOn, isTrue);
      expect(status.dtcCount, 3);
    });

    test('decodes multi-frame ISO-TP VIN response', () {
      // VIN "1HGCM82633A004352"
      const response =
          '0: 49 02 01 31 48 47\n'
          '1: 43 4D 38 32 36 33 33\n'
          '2: 41 30 30 34 33 35 32';
      expect(Obd2Decoder.decodeVin(response), '1HGCM82633A004352');
    });

    test('decodes Mode 09 ECU name', () {
      // "ECM-EngineControl"
      const response = '49 0A 01 45 43 4D';
      expect(Obd2Decoder.decodeMode09Ascii(response, pidHex: '0A'), 'ECM');
    });
  });

  group('DTC dictionary and ScanRecord storage model', () {
    test('looks up Arabic, English, and Turkish DTC descriptions', () {
      expect(DtcDictionary.describe('P0301', 'ar'), isNotNull);
      expect(DtcDictionary.describe('P0301', 'en'), contains('Misfire'));
      expect(DtcDictionary.describe('p0171', 'tr'), isNotNull);
      expect(DtcDictionary.describe('P9999', 'en'), isNull);
    });

    test('round-trips ScanRecord through JSON and formats report', () {
      final record = ScanRecord(
        id: 'test-1',
        timestampIso: '2026-12-18T12:00:00.000Z',
        isDemo: true,
        adapterName: 'Toyota Camry 2020 (DEMO)',
        protocol: 'DEMO',
        vin: 'DEMO1234567890001',
        milOn: true,
        storedCount: 1,
        codes: const [
          SavedDtcItem(
            code: 'P0301',
            pending: false,
            description: 'Cylinder 1 Misfire Detected',
          ),
        ],
      );

      final restored = ScanRecord.fromJson(record.toJson());
      expect(restored.id, record.id);
      expect(restored.vin, record.vin);
      expect(restored.codes.single.code, 'P0301');

      final reportAr = restored.formatAsReportText(languageCode: 'ar');
      expect(reportAr, contains('P0301'));
      expect(reportAr, contains('DEMO'));
    });
  });
}
