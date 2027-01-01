import 'dart:io';
import 'env_io.dart';

/// خواندن امن کلیدها از فایل .env کنار اجرا یا از --dart-define
class AppConfig {
  static Map<String, String> _env = {};

  static Future<void> load() async {
    _env = await loadEnvFile();
  }

  static String get(String key, {String fallback = ''}) {
    final fromDefine = String.fromEnvironment(key);
    if (fromDefine.isNotEmpty) return fromDefine;
    final v = _env[key];
    if (v != null && v.trim().isNotEmpty) return v.trim();
    return fallback;
  }

  static String get articleProvider => get('ARTICLE_SEARCH_PROVIDER', fallback: 'tavily');
  static String get articleApiKey => get('ARTICLE_SEARCH_API_KEY');
  static String get translatorApiKey => get('TRANSLATOR_API_KEY');
  static String get translatorBaseUrl => get('TRANSLATOR_BASE_URL', fallback: 'https://api.openai.com/v1');
  static String get translatorModel => get('TRANSLATOR_MODEL', fallback: 'gpt-4o-mini');
}

