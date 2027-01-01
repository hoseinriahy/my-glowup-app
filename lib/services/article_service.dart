import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import 'config_service.dart';

class ArticleService {
  ArticleService._();
  static final ArticleService instance = ArticleService._();

  static const Map<String, String> topics = {
    'رشد فردی': 'self improvement glow up personal growth',
    'ورزش و تناسب اندام': 'fitness workout weight loss exercise',
    'خودشناسی': 'self awareness mindfulness psychology',
  };

  /// جست‌وجوی مقاله. در صورت نبود کلید یا اینترنت، خطای قابل‌فهم پرتاب می‌شود.
  Future<List<Article>> search({
    required String query,
    required String topic,
    required DateTime from,
    required DateTime to,
  }) async {
    final key = AppConfig.articleApiKey;
    if (key.isEmpty) {
      throw Exception('کلید جست‌وجوی مقاله تنظیم نشده است. فایل .env را پر کنید یا از مقالات ذخیره‌شده استفاده کنید.');
    }
    final provider = AppConfig.articleProvider;
    final fullQuery = '${topics[topic] ?? topic} $query'.trim();
    try {
      if (provider == 'newsapi') {
        return _searchNewsApi(fullQuery, key, from, to, topic);
      } else if (provider == 'serpapi') {
        return _searchSerpApi(fullQuery, key, from, to, topic);
      } else {
        return _searchTavily(fullQuery, key, from, to, topic);
      }
    } on Exception {
      rethrow;
    } catch (_) {
      throw Exception('جست‌وجو ناموفق بود. اتصال اینترنت را بررسی کنید.');
    }
  }

  Future<List<Article>> _searchTavily(String q, String key, DateTime from, DateTime to, String topic) async {
    final res = await http
        .post(
          Uri.parse('https://api.tavily.com/search'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'api_key': key,
            'query': q,
            'search_depth': 'basic',
            'max_results': 10,
            'start_date': _iso(from),
            'end_date': _iso(to),
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw Exception('خطای سرویس جست‌وجو (${res.statusCode})');
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final results = (data['results'] as List? ?? []);
    return results.map<Article>((r) {
      final url = r['url'] as String? ?? '';
      final content = (r['content'] as String? ?? '');
      return Article(
        title: r['title'] as String? ?? 'بدون عنوان',
        summary: content.length > 400 ? '${content.substring(0, 400)}…' : content,
        persianSummary: '',
        source: Uri.tryParse(url)?.host.replaceFirst('www.', '') ?? 'منبع',
        url: url,
        topic: topic,
        publishedAt: _parseDate(r['published_date']) ?? DateTime.now(),
      );
    }).where((a) => a.url.isNotEmpty).toList();
  }

  Future<List<Article>> _searchSerpApi(String q, String key, DateTime from, DateTime to, String topic) async {
    final uri = Uri.https('serpapi.com', '/search.json', {
      'q': q,
      'api_key': key,
      'tbm': 'nws',
      'tbs': 'cdr:1,cd_min:${from.month}/${from.day}/${from.year},cd_max:${to.month}/${to.day}/${to.year}',
      'num': '10',
    });
    final res = await http.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw Exception('خطای سرویس جست‌وجو (${res.statusCode})');
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final results = (data['news_results'] as List? ?? []);
    return results.map<Article>((r) {
      final url = r['link'] as String? ?? '';
      final snippet = r['snippet'] as String? ?? '';
      return Article(
        title: r['title'] as String? ?? 'بدون عنوان',
        summary: snippet,
        persianSummary: '',
        source: r['source'] as String? ?? (Uri.tryParse(url)?.host ?? 'منبع'),
        url: url,
        topic: topic,
        publishedAt: _parseDate(r['date']) ?? DateTime.now(),
      );
    }).where((a) => a.url.isNotEmpty).toList();
  }

  Future<List<Article>> _searchNewsApi(String q, String key, DateTime from, DateTime to, String topic) async {
    final uri = Uri.https('newsapi.org', '/v2/everything', {
      'q': q,
      'from': _iso(from),
      'to': _iso(to),
      'language': 'en',
      'sortBy': 'publishedAt',
      'pageSize': '10',
      'apiKey': key,
    });
    final res = await http.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw Exception('خطای سرویس جست‌وجو (${res.statusCode})');
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final results = (data['articles'] as List? ?? []);
    return results.map<Article>((r) {
      final url = r['url'] as String? ?? '';
      final desc = r['description'] as String? ?? '';
      final source = (r['source'] is Map ? r['source']['name'] : null) as String? ?? 'منبع';
      return Article(
        title: r['title'] as String? ?? 'بدون عنوان',
        summary: desc,
        persianSummary: '',
        source: source,
        url: url,
        topic: topic,
        publishedAt: _parseDate(r['publishedAt']) ?? DateTime.now(),
      );
    }).where((a) => a.url.isNotEmpty).toList();
  }

  /// ترجمه/چکیده فارسی. اگر کلید هوش مصنوعی نباشد، خلاصه فارسی محلی ساخته می‌شود.
  Future<String> translateToPersian(Article article) async {
    final key = AppConfig.translatorApiKey;
    if (key.isEmpty) {
      return _localPersianSummary(article);
    }
    try {
      final res = await http
          .post(
            Uri.parse('${AppConfig.translatorBaseUrl}/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $key',
            },
            body: jsonEncode({
              'model': AppConfig.translatorModel,
              'temperature': 0.3,
              'messages': [
                {
                  'role': 'system',
                  'content': 'تو یک مترجم و خلاصه‌ساز حرفه‌ای فارسی هستی. متن انگلیسی مقاله را به فارسی روان و خلاصه (حداکثر ۵ جمله) ترجمه کن. فقط متن فارسی را برگردان.'
                },
                {'role': 'user', 'content': 'عنوان: ${article.title}\n\nمتن: ${article.summary}'},
              ],
            }),
          )
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) return _localPersianSummary(article);
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final content = data['choices']?[0]?['message']?['content'] as String?;
      if (content == null || content.trim().isEmpty) return _localPersianSummary(article);
      return content.trim();
    } catch (_) {
      return _localPersianSummary(article);
    }
  }

  String _localPersianSummary(Article a) {
    final t = a.title.trim();
    final s = a.summary.trim();
    final buffer = StringBuffer();
    buffer.writeln('موضوع: «${a.topic}»');
    buffer.writeln('این مقاله با عنوان «$t» از منبع ${a.source} منتشر شده است.');
    if (s.isNotEmpty) {
      buffer.writeln('چکیده انگلیسی:');
      buffer.writeln(s);
    }
    buffer.writeln('\n(برای ترجمه روان فارسی، کلید TRANSLATOR_API_KEY را در فایل .env تنظیم کنید.)');
    return buffer.toString();
  }

  String _iso(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }
}
