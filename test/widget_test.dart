import 'package:flutter_test/flutter_test.dart';
import 'package:hamrah_man/core/jalali.dart';

void main() {
  test('Jalali conversion sanity', () {
    final j = Jalali.toJalali(DateTime(2025, 3, 21));
    expect(j[0], 1404);
    expect(j[1], 1);
    expect(j[2], 1);
    final d = Jalali.fromJalali(1404, 1, 1);
    expect(d.year, 2025);
    expect(d.month, 3);
    expect(d.day, 21);
  });

  test('Jalali format', () {
    final s = Jalali.format(Jalali.fromJalali(1404, 1, 1));
    expect(s, '1404/01/01');
  });
}
