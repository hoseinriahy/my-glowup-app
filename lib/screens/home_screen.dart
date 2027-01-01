import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/jalali.dart';
import '../services/database_service.dart';
import '../models/models.dart';
import 'tasks_screen.dart';
import 'finance_screen.dart';
import 'nutrition_screen.dart';
import 'articles_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  int _refreshKey = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _Dashboard(onOpenTab: (i) => setState(() { _index = i; _refreshKey++; })),
      TasksScreen(key: ValueKey('tasks$_refreshKey')),
      FinanceScreen(key: ValueKey('fin$_refreshKey')),
      NutritionScreen(key: ValueKey('nut$_refreshKey')),
      ArticlesScreen(key: ValueKey('art$_refreshKey')),
    ];
    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() { _index = i; _refreshKey++; }),
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.primary.withOpacity(0.15),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'خانه'),
          NavigationDestination(icon: Icon(Icons.checklist_outlined), selectedIcon: Icon(Icons.checklist), label: 'کارها'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'مالی'),
          NavigationDestination(icon: Icon(Icons.restaurant_outlined), selectedIcon: Icon(Icons.restaurant), label: 'تغذیه'),
          NavigationDestination(icon: Icon(Icons.article_outlined), selectedIcon: Icon(Icons.article), label: 'مقاله'),
        ],
      ),
    );
  }
}

class _Dashboard extends StatefulWidget {
  final ValueChanged<int> onOpenTab;
  const _Dashboard({required this.onOpenTab});
  @override
  State<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<_Dashboard> {
  List<TaskItem> _tasks = [];
  List<Transaction> _txs = [];
  List<FoodEntry> _foods = [];
  UserProfile _profile = UserProfile();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final db = DatabaseService.instance;
      final t = await db.getTasks();
      final tx = await db.getTransactions();
      final f = await db.getFoods(DateTime.now());
      final p = await db.getProfile();
      if (!mounted) return;
      setState(() {
        _tasks = t; _txs = tx; _foods = f; _profile = p; _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMsg(context, 'خطا در بارگذاری اطلاعات', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayTasks = _tasks.where((t) => !t.done && _sameDay(t.dueAt, now)).toList();
    final doneToday = _tasks.where((t) => t.done && _sameDay(t.dueAt, now)).length;
    final totalIn = _txs.where((t) => t.type == 'income').fold<double>(0, (s, t) => s + t.amount);
    final totalOut = _txs.where((t) => t.type == 'expense').fold<double>(0, (s, t) => s + t.amount);
    final cal = _foods.fold<double>(0, (s, f) => s + f.calories);
    final target = _profile.dailyTarget;

    return Scaffold(
      appBar: AppBar(
        title: const Text('دستیار شخصی زهرا'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'تنظیمات و پشتیبان‌گیری',
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              _load();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  Container(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppTheme.primary, Color(0xFF2FAE8E)]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(Jalali.longFormat(now), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text('سلام! امروز ${todayTasks.length} کار در پیش داری', style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(child: _miniStat('انجام‌شده امروز', '$doneToday', Icons.task_alt)),
                            const SizedBox(width: 8),
                            Expanded(child: _miniStat('کالری امروز', '${Jalali.formatNumber(cal)} / ${Jalali.formatNumber(target)}', Icons.local_fire_department)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Expanded(child: _summaryCard('موجودی', Jalali.formatNumber(totalIn - totalOut), 'تومان', AppTheme.primary, () => widget.onOpenTab(2))),
                        const SizedBox(width: 8),
                        Expanded(child: _summaryCard('دخل کل', Jalali.formatNumber(totalIn), 'تومان', Colors.blue, () => widget.onOpenTab(2))),
                        const SizedBox(width: 8),
                        Expanded(child: _summaryCard('خرج کل', Jalali.formatNumber(totalOut), 'تومان', AppTheme.danger, () => widget.onOpenTab(2))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _sectionHeader('کارهای امروز', () => widget.onOpenTab(1)),
                  if (todayTasks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: Text('کاری برای امروز ثبت نشده است.')),
                    )
                  else
                    ...todayTasks.take(4).map((t) => Card(
                          child: ListTile(
                            leading: Icon(Icons.flag, color: _priorityColor(t.priority)),
                            title: Text(t.title),
                            subtitle: Text('${Jalali.format(t.dueAt, time: true)} • ${t.category}'),
                            trailing: Text(_priorityLabel(t.priority), style: TextStyle(color: _priorityColor(t.priority), fontSize: 12)),
                          ),
                        )),
                  _sectionHeader('وضعیت تغذیه امروز', () => widget.onOpenTab(3)),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${Jalali.formatNumber(cal)} از ${Jalali.formatNumber(target)} کالری', style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: target <= 0 ? 0 : (cal / target).clamp(0, 1),
                              minHeight: 12,
                              backgroundColor: Colors.grey.shade200,
                              color: cal > target ? AppTheme.danger : AppTheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(cal > target ? 'از سقف مجاز عبور کرده‌ای.' : '${Jalali.formatNumber(target - cal)} کالری باقی مانده است.', style: TextStyle(color: cal > target ? AppTheme.danger : Colors.grey.shade700)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _miniStat(String label, String value, IconData icon) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                  Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _summaryCard(String title, String value, String unit, Color color, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              const SizedBox(height: 4),
              FittedBox(child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14))),
              Text(unit, style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
            ],
          ),
        ),
      );

  Widget _sectionHeader(String title, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            TextButton(onPressed: onTap, child: const Text('مشاهده همه')),
          ],
        ),
      );

  Color _priorityColor(int p) => p == 2 ? AppTheme.danger : (p == 1 ? AppTheme.secondary : Colors.green);
  String _priorityLabel(int p) => p == 2 ? 'فوری' : (p == 1 ? 'متوسط' : 'کم');
}
