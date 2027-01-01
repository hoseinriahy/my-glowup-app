import 'dart:io';

Future<Map<String, String>> loadEnvFile() async {
  final result = <String, String>{};
  try {
    final f = File('.env');
    if (await f.exists()) {
      final lines = await f.readAsLines();
      for (final line in lines) {
        final t = line.trim();
        if (t.isEmpty || t.startsWith('#')) continue;
        final idx = t.indexOf('=');
        if (idx <= 0) continue;
        result[t.substring(0, idx).trim()] = t.substring(idx + 1).trim();
      }
    }
  } catch (_) {}
  return result;
}
