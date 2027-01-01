// تبدیل تاریخ میلادی و شمسی (الگوریتم استاندارد jalaali)
class Jalali {
  static const int _breaks = -61;
  static const List<int> _gDaysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  static const List<int> _jDaysInMonth = [31, 31, 31, 31, 31, 31, 30, 30, 30, 30, 30, 29];

  static int _div(int a, int b) => (a / b).truncate();
  static int _mod(int a, int b) => a - _div(a, b) * b;

  static List<int> _d2g(int jy, int jm, int jd) {
    int jy1 = jy - 979;
    int jm1 = jm - 1;
    int jd1 = jd - 1;
    int jDayNo = 365 * jy1 + _div(jy1, 33) * 8 + _div(_mod(jy1, 33) + 3, 4);
    for (int i = 0; i < jm1; i++) {
      jDayNo += _jDaysInMonth[i];
    }
    jDayNo += jd1;
    int gDayNo = jDayNo + 79;
    int gy = 1600 + 400 * _div(gDayNo, 146097);
    gDayNo = _mod(gDayNo, 146097);
    bool leap = true;
    if (gDayNo >= 36525) {
      gDayNo--;
      gy += 100 * _div(gDayNo, 36524);
      gDayNo = _mod(gDayNo, 36524);
      if (gDayNo >= 365) gDayNo++; else leap = false;
    }
    gy += 4 * _div(gDayNo, 1461);
    gDayNo = _mod(gDayNo, 1461);
    if (gDayNo >= 366) {
      leap = false;
      gDayNo--;
      gy += _div(gDayNo, 365);
      gDayNo = _mod(gDayNo, 365);
    }
    int gd = gDayNo + 1;
    List<int> gMonth = [0, 31, leap ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    int gm = 0;
    while (gm < 12 && gd > gMonth[gm]) {
      gd -= gMonth[gm];
      gm++;
    }
    return [gy, gm, gd];
  }

  static List<int> _g2d(int gy, int gm, int gd) {
    int gy1 = gy - 1600;
    int gm1 = gm - 1;
    int gd1 = gd - 1;
    int gDayNo = 365 * gy1 + _div(gy1 + 3, 4) - _div(gy1 + 99, 100) + _div(gy1 + 399, 400);
    for (int i = 0; i < gm1; i++) {
      gDayNo += _gDaysInMonth[i];
    }
    if (gm1 > 1) {
      bool gLeap = (gy % 4 == 0 && gy % 100 != 0) || gy % 400 == 0;
      if (gLeap) gDayNo++;
    }
    gDayNo += gd1;
    int jDayNo = gDayNo - 79;
    int jNp = _div(jDayNo, 12053);
    jDayNo = _mod(jDayNo, 12053);
    int jy = 979 + 33 * jNp + 4 * _div(jDayNo, 1461);
    jDayNo = _mod(jDayNo, 1461);
    if (jDayNo >= 366) {
      jy += _div(jDayNo - 1, 365);
      jDayNo = _mod(jDayNo - 1, 365);
    }
    int jm = 0;
    while (jm < 11 && jDayNo >= _jDaysInMonth[jm]) {
      jDayNo -= _jDaysInMonth[jm];
      jm++;
    }
    int jd = jDayNo + 1;
    return [jy, jm + 1, jd];
  }

  static bool isLeapJalali(int jy) => _g2d(jy + 621, 3, 21)[0] == jy && _d2g(jy, 12, 30)[1] == 3 && _d2g(jy, 12, 30)[2] == 20;

  static int monthDays(int jy, int jm) {
    if (jm <= 6) return 31;
    if (jm <= 11) return 30;
    return isLeapJalali(jy) ? 30 : 29;
  }

  /// تاریخ شمسی به صورت رشته «۱۴۰۵/۱۰/۱۰»
  static String format(DateTime date, {bool time = false}) {
    final j = _g2d(date.year, date.month, date.day);
    String two(int n) => n.toString().padLeft(2, '0');
    final s = '${j[0]}/${two(j[1])}/${two(j[2])}';
    if (!time) return s;
    return '$s ${two(date.hour)}:${two(date.minute)}';
  }

  static String monthName(int m) {
    const names = ['فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور', 'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'];
    return names[(m - 1).clamp(0, 11)];
  }

  static String weekdayName(DateTime d) {
    const names = ['دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنج‌شنبه', 'جمعه', 'شنبه', 'یکشنبه'];
    return names[d.weekday - 1];
  }

  static String longFormat(DateTime date) {
    final j = _g2d(date.year, date.month, date.day);
    return '${weekdayName(date)} ${j[2]} ${monthName(j[1])} ${j[0]}';
  }

  static DateTime fromJalali(int jy, int jm, int jd, {int hour = 0, int minute = 0}) {
    final g = _d2g(jy, jm, jd);
    return DateTime(g[0], g[1], g[2], hour, minute);
  }

  static List<int> toJalali(DateTime d) => _g2d(d.year, d.month, d.day);

  static String relativeDay(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(d.year, d.month, d.day);
    final diff = target.difference(today).inDays;
    if (diff == 0) return 'امروز';
    if (diff == 1) return 'فردا';
    if (diff == -1) return 'دیروز';
    return format(d);
  }

  static String formatNumber(num n) {
    final s = n.round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final ch = s[i];
      final idx = s.length - i;
      if (i > 0 && idx % 3 == 0) buf.write('٬');
      buf.write(ch);
    }
    return buf.toString();
  }
}
