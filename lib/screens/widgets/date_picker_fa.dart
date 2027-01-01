import 'package:flutter/material.dart';
import '../../core/jalali.dart';
import '../../core/theme.dart';

/// انتخابگر تاریخ شمسی + ساعت
Future<DateTime?> pickJalaliDateTime(BuildContext context, DateTime initial) async {
  final j = Jalali.toJalali(initial);
  int year = j[0], month = j[1], day = j[2];
  int hour = initial.hour, minute = initial.minute;

  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setState) {
        final days = Jalali.monthDays(year, month);
        if (day > days) day = days;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('انتخاب تاریخ و ساعت', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: year,
                      decoration: const InputDecoration(labelText: 'سال'),
                      items: List.generate(11, (i) => 1400 + i).map((y) => DropdownMenuItem(value: y, child: Text('$y'))).toList(),
                      onChanged: (v) => setState(() => year = v!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: month,
                      decoration: const InputDecoration(labelText: 'ماه'),
                      items: List.generate(12, (i) => i + 1).map((m) => DropdownMenuItem(value: m, child: Text(Jalali.monthName(m)))).toList(),
                      onChanged: (v) => setState(() => month = v!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: day,
                      decoration: const InputDecoration(labelText: 'روز'),
                      items: List.generate(days, (i) => i + 1).map((d) => DropdownMenuItem(value: d, child: Text('$d'))).toList(),
                      onChanged: (v) => setState(() => day = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: hour,
                      decoration: const InputDecoration(labelText: 'ساعت'),
                      items: List.generate(24, (i) => i).map((h) => DropdownMenuItem(value: h, child: Text(h.toString().padLeft(2, '0')))).toList(),
                      onChanged: (v) => setState(() => hour = v!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: (minute ~/ 5) * 5,
                      decoration: const InputDecoration(labelText: 'دقیقه'),
                      items: List.generate(12, (i) => i * 5).map((m) => DropdownMenuItem(value: m, child: Text(m.toString().padLeft(2, '0')))).toList(),
                      onChanged: (v) => setState(() => minute = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(ctx, Jalali.fromJalali(year, month, day, hour: hour, minute: minute)),
                icon: const Icon(Icons.check),
                label: const Text('تأیید'),
              ),
            ],
          ),
        );
      });
    },
  );
}
