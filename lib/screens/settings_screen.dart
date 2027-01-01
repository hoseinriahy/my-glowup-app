import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme.dart';
import '../core/jalali.dart';
import '../services/database_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;

  Future<void> _backup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final dir = await getApplicationDocumentsDirectory();
      final stamp = Jalali.format(DateTime.now()).replaceAll('/', '-');
      final dest = File(p.join(dir.path, 'hamrah_man_backup_$stamp.db'));
      await DatabaseService.instance.backupTo(dest);
      if (!mounted) return;
      setState(() => _busy = false);
      showMsg(context, 'نسخه پشتیبان ساخته شد: ${p.basename(dest.path)}');
      await _askShare(dest);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMsg(context, 'خطا در تهیه نسخه پشتیبان', error: true);
    }
  }

  Future<void> _askShare(File backup) async {
    if (!mounted) return;
    final share = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('نسخه پشتیبان آماده است'),
        content: Text('فایل پشتیبان در حافظه برنامه ذخیره شد:\n${backup.path}\n\nآیا می‌خواهید آن را در جای دیگری (مثل Google Drive یا تلگرام) ذخیره یا ارسال کنید؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('بستن')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('اشتراک‌گذاری')),
        ],
      ),
    );
    if (share == true) {
      try {
        await Share.shareXFiles([XFile(backup.path)], subject: 'نسخه پشتیبان دستیار شخصی زهرا');
      } catch (_) {
        if (mounted) showMsg(context, 'اشتراک‌گذاری ناموفق بود؛ فایل در مسیر بالا ذخیره است', error: true);
      }
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['db'],
        withData: false,
      );
      if (result == null || result.files.single.path == null) return;
      final file = File(result.files.single.path!);
      if (!mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('بازیابی نسخه پشتیبان'),
          content: const Text('تمام اطلاعات فعلی (کارها، تراکنش‌ها، وعده‌ها، مقالات ذخیره‌شده و مشخصات) با محتوای فایل پشتیبان جایگزین می‌شود. ادامه می‌دهید؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('انصراف')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('بازیابی', style: TextStyle(color: AppTheme.danger))),
          ],
        ),
      );
      if (ok != true) return;
      setState(() => _busy = true);
      await DatabaseService.instance.restoreFrom(file);
      if (!mounted) return;
      setState(() => _busy = false);
      showMsg(context, 'اطلاعات با موفقیت بازیابی شد. برای دیدن تغییرات، تب‌ها را جابه‌جا کنید.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMsg(context, 'خطا در بازیابی نسخه پشتیبان. فایل معتبر است؟', error: true);
    }
  }

  Future<void> _showPath() async {
    try {
      final path = await DatabaseService.instance.databasePath();
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('مسیر پایگاه داده'),
          content: SelectableText(path),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('بستن'))],
        ),
      );
    } catch (_) {
      if (mounted) showMsg(context, 'مسیر پایگاه داده در دسترس نیست', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات و پشتیبان‌گیری')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.backup_outlined, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Text('پشتیبان‌گیری و بازیابی', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'همه اطلاعات شما به‌صورت محلی روی همین دستگاه ذخیره می‌شود. برای جلوگیری از از دست رفتن داده‌ها، به‌صورت دوره‌ای نسخه پشتیبان بگیرید.',
                    style: TextStyle(fontSize: 12, height: 1.7, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _busy ? null : _backup,
                      icon: const Icon(Icons.save_alt),
                      label: Text(_busy ? 'لطفاً صبر کنید...' : 'تهیه نسخه پشتیبان'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _restore,
                      icon: const Icon(Icons.restore),
                      label: const Text('بازیابی از فایل پشتیبان'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: _showPath,
                      icon: const Icon(Icons.folder_outlined, size: 18),
                      label: const Text('نمایش مسیر فایل پایگاه داده'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.key_outlined, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Text('کلیدهای سرویس مقاله', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'برای فعال‌سازی جست‌وجوی مقاله و ترجمه آنلاین، فایل .env کنار پروژه را با کلیدهای خود پر کنید و برنامه را دوباره اجرا کنید (flutter run --dart-define=... نیز پشتیبانی می‌شود). بدون کلید، جست‌وجو غیرفعال و ترجمه به چکیده محلی محدود می‌شود.',
                    style: TextStyle(fontSize: 12, height: 1.7, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Text('درباره دستیار شخصی زهرا', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('نسخه ۱.۰.۰', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(
                    'دستیار شخصی زهرا یک دستیار شخصی آفلاین است که برای مدیریت کارها و یادآوری‌ها، ثبت دخل و خرج، محاسبه کالری و پیشنهاد غذا، و جست‌وجو و ترجمه مقاله طراحی شده است. اطلاعات شما محلی نگهداری می‌شود و به هیچ سروری ارسال نمی‌شود.',
                    style: TextStyle(fontSize: 12, height: 1.7, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      'سلب مسئولیت: محاسبات کالری و پیشنهادهای غذایی جنبه عمومی دارند و جایگزین مشاوره پزشک یا متخصص تغذیه نیستند.',
                      style: TextStyle(fontSize: 11, height: 1.6, color: Colors.brown.shade700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
