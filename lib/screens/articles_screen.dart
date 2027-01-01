import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme.dart';
import '../core/jalali.dart';
import '../models/models.dart';
import '../services/article_service.dart';
import '../services/database_service.dart';
import 'widgets/date_picker_fa.dart';

class ArticlesScreen extends StatefulWidget {
  const ArticlesScreen({super.key});
  @override
  State<ArticlesScreen> createState() => _ArticlesScreenState();
}

class _ArticlesScreenState extends State<ArticlesScreen> {
  final _queryCtrl = TextEditingController();
  String _topic = ArticleService.topics.keys.first;
  late DateTime _from;
  late DateTime _to;
  bool _searching = false;
  List<Article> _results = [];
  List<Article> _bookmarks = [];
  bool _showBookmarks = false;
  final Set<String> _translating = {};
  final Map<String, String> _translations = {};

  @override
  void initState() {
    super.initState();
    _to = DateTime.now();
    _from = _to.subtract(const Duration(days: 30));
    _loadBookmarks();
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadBookmarks() async {
    try {
      final list = await DatabaseService.instance.getBookmarkedArticles();
      if (!mounted) return;
      setState(() => _bookmarks = list);
    } catch (_) {
      if (mounted) showMsg(context, 'خطا در بارگذاری مقالات ذخیره‌شده', error: true);
    }
  }

  Future<void> _pickDate(bool isFrom) async {
    final picked = await pickJalaliDateTime(context, isFrom ? _from : _to);
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = picked;
        if (_from.isAfter(_to)) _to = _from;
      } else {
        _to = picked;
        if (_to.isBefore(_from)) _from = _to;
      }
    });
  }

  Future<void> _search() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = true;
      _showBookmarks = false;
      _results = [];
    });
    try {
      final list = await ArticleService.instance.search(
        query: _queryCtrl.text.trim(),
        topic: _topic,
        from: _from,
        to: _to,
      );
      if (!mounted) return;
      setState(() {
        _results = list;
        _searching = false;
      });
      if (list.isEmpty) showMsg(context, 'مقاله‌ای در این بازه زمانی پیدا نشد');
    } catch (e) {
      if (!mounted) return;
      setState(() => _searching = false);
      final msg = e.toString().replaceFirst('Exception: ', '');
      showMsg(context, msg, error: true);
    }
  }

  Future<void> _translate(Article a) async {
    setState(() => _translating.add(a.url));
    try {
      final text = await ArticleService.instance.translateToPersian(a);
      if (!mounted) return;
      setState(() {
        _translations[a.url] = text;
        _translating.remove(a.url);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _translating.remove(a.url));
      showMsg(context, 'ترجمه ناموفق بود', error: true);
    }
  }

  Future<void> _toggleBookmark(Article a) async {
    try {
      final already = _bookmarks.any((b) => b.url == a.url);
      if (already) {
        final match = _bookmarks.firstWhere((b) => b.url == a.url);
        if (match.id != null) await DatabaseService.instance.removeBookmark(match.id!);
        if (mounted) showMsg(context, 'از ذخیره‌شده‌ها حذف شد');
      } else {
        final copy = Article(
          title: a.title,
          summary: a.summary,
          persianSummary: _translations[a.url] ?? a.persianSummary,
          source: a.source,
          url: a.url,
          topic: a.topic,
          publishedAt: a.publishedAt,
          bookmarked: true,
        );
        await DatabaseService.instance.saveArticle(copy);
        if (mounted) showMsg(context, 'مقاله برای مطالعه آفلاین ذخیره شد');
      }
      await _loadBookmarks();
    } catch (_) {
      if (mounted) showMsg(context, 'خطا در ذخیره مقاله', error: true);
    }
  }

  Future<void> _deleteBookmark(Article a) async {
    if (a.id == null) return;
    try {
      await DatabaseService.instance.removeBookmark(a.id!);
      await _loadBookmarks();
      if (mounted) showMsg(context, 'حذف شد');
    } catch (_) {
      if (mounted) showMsg(context, 'خطا در حذف', error: true);
    }
  }

  void _share(Article a) {
    Share.share('${a.title}\n${a.url}', subject: a.title);
  }

  void _copyLink(Article a) {
    Clipboard.setData(ClipboardData(text: a.url));
    showMsg(context, 'لینک کپی شد');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مقاله و یادگیری'),
        actions: [
          IconButton(
            tooltip: 'ذخیره‌شده‌ها',
            icon: Icon(_showBookmarks ? Icons.search : Icons.bookmarks_outlined),
            onPressed: () => setState(() => _showBookmarks = !_showBookmarks),
          ),
        ],
      ),
      body: _showBookmarks ? _bookmarksView() : _searchView(),
    );
  }

  Widget _searchView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('جست‌وجوی مقاله', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: ArticleService.topics.keys.map((t) {
                    final selected = _topic == t;
                    return ChoiceChip(
                      label: Text(t, style: TextStyle(fontSize: 12, color: selected ? Colors.white : Colors.black87)),
                      selected: selected,
                      selectedColor: AppTheme.primary,
                      onSelected: (_) => setState(() => _topic = t),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _queryCtrl,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: const InputDecoration(
                    labelText: 'موضوع یا کلیدواژه (مثلاً عادت‌سازی)',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(true),
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text('از ${Jalali.format(_from)}', style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(false),
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text('تا ${Jalali.format(_to)}', style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _searching ? null : _search,
                    icon: _searching
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.search),
                    label: Text(_searching ? 'در حال جست‌وجو...' : 'جست‌وجو'),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'جست‌وجو به اینترنت نیاز دارد؛ مقالات ذخیره‌شده در حالت آفلاین قابل مطالعه هستند.',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ),
        if (_results.isEmpty && !_searching)
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                Icon(Icons.article_outlined, size: 56, color: Colors.grey.shade400),
                const SizedBox(height: 10),
                Text('هنوز مقاله‌ای جست‌وجو نکرده‌اید', style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
          ),
        ..._results.map((a) => _articleCard(a, bookmarked: _bookmarks.any((b) => b.url == a.url))),
      ],
    );
  }

  Widget _bookmarksView() {
    if (_bookmarks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bookmark_border, size: 60, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text('هنوز مقاله‌ای ذخیره نکرده‌اید', style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 6),
              Text('با زدن آیکون نشانک روی هر مقاله، آن را برای مطالعه آفلاین نگه دارید.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
      children: _bookmarks.map((a) => _articleCard(a, bookmarked: true, isBookmarkView: true)).toList(),
    );
  }

  Widget _articleCard(Article a, {required bool bookmarked, bool isBookmarkView = false}) {
    final translated = _translations[a.url] ?? a.persianSummary;
    final isTranslating = _translating.contains(a.url);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, height: 1.5)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _tag(a.topic, AppTheme.primary),
                _tag(a.source, Colors.blueGrey),
                _tag(Jalali.format(a.publishedAt), Colors.grey),
              ],
            ),
            if (a.summary.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(a.summary, maxLines: 4, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, height: 1.6, color: Colors.grey.shade800)),
            ],
            if (translated.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFE6F4EF), borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ترجمه / چکیده فارسی', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                    const SizedBox(height: 4),
                    Text(translated, style: const TextStyle(fontSize: 13, height: 1.7)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                TextButton.icon(
                  onPressed: isTranslating ? null : () => _translate(a),
                  icon: isTranslating
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.translate, size: 18),
                  label: Text(isTranslating ? 'در حال ترجمه...' : 'ترجمه فارسی', style: const TextStyle(fontSize: 12)),
                ),
                TextButton.icon(
                  onPressed: () => _toggleBookmark(a),
                  icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border, size: 18),
                  label: Text(bookmarked ? 'ذخیره شده' : 'ذخیره آفلاین', style: const TextStyle(fontSize: 12)),
                ),
                TextButton.icon(
                  onPressed: () => _share(a),
                  icon: const Icon(Icons.share, size: 16),
                  label: const Text('اشتراک', style: TextStyle(fontSize: 12)),
                ),
                TextButton.icon(
                  onPressed: () => _copyLink(a),
                  icon: const Icon(Icons.link, size: 18),
                  label: const Text('کپی لینک', style: TextStyle(fontSize: 12)),
                ),
                if (isBookmarkView)
                  TextButton.icon(
                    onPressed: () => _deleteBookmark(a),
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.danger),
                    label: const Text('حذف', style: TextStyle(fontSize: 12, color: AppTheme.danger)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
      );
}
