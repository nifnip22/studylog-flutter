import 'package:flutter_test/flutter_test.dart';
import 'package:studylog_flutter/services/notifikasi_lokal.dart';

void main() {
  group('NotifikasiLokal.bacaTanggal', () {
    test('format tenggat LMS "15 Des 2026"', () {
      final t = NotifikasiLokal.bacaTanggal('15 Des 2026');
      expect(t, DateTime(2026, 12, 15));
    });

    test('format ujian "Senin, 12 Jan 2027"', () {
      final t = NotifikasiLokal.bacaTanggal('Senin, 12 Jan 2027');
      expect(t, DateTime(2027, 1, 12));
    });

    test('format rentang kalender "14 - 20 Des 2026"', () {
      final t = NotifikasiLokal.bacaTanggal('14 - 20 Des 2026');
      expect(t, DateTime(2026, 12, 14));
    });

    test('teks tanpa tanggal mengembalikan null', () {
      expect(NotifikasiLokal.bacaTanggal('tanpa tanggal'), isNull);
    });
  });
}
