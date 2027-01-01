import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/jalali.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import 'widgets/date_picker_fa.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});
  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  List<Transaction> _txs = [];
  bool _loading = true;

  static const incomeCats = ['حقوق', 'پاداش', 'فروش', 'هدیه', 'سایر'];
  static const expenseCats = ['غذا', 'خرید', 'قبض', 'اجاره', 'حمل‌ونقل', 'درمان', 'تفریح', 'سایر'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await DatabaseService.instance.getTransactions();
      if (!mounted) return;
      setState(() { _txs = list; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMsg(context, 'خطا در خواندن تراکنش‌ها', error: true);
    }
  }

  double get _income => _txs.where((t) => t.type == 'income').fold(0, (s, t) => s + t.amount);
  double get _expense => _txs.where((t) => t.type == 'expense').fold(0, (s, t) => s + t.amount);

  Future<void> _openEditor([Transaction? tx]) async {
    final result = await showModalBottomSheet<Transaction>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => TransactionEditor(transaction: tx),
    );
    if (result == null) return;
    try {
      if (result.id == null) {
        await DatabaseService.instance.insertTransaction(result);
      } else {
        await DatabaseService.instance.updateTransaction(result);
      }
      await _load();
      if (mounted) showMsg(context, tx == null ? 'تراکنش ثبت شد' : 'تراکنش ویرایش شد');
    } catch (_) {
      if (mounted) showMsg(context, 'خطا در ذخیره تراکنش', error: true);
    }
  }

  Future<void> _delete(Transaction tx) async {
    try {
      await DatabaseService.instance.deleteTransaction(tx.id!);
      await _load();
      if (mounted) showMsg(context, 'تراکنش حذف شد');
    } catch (_) {
      if (mounted) showMsg(context, 'خطا در حذف تراکنش', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مدیریت مالی')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('تراکنش جدید'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 90),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: _stat('مجموع دخل', _income, Colors.blue)),
                            const SizedBox(width: 8),
                            Expanded(child: _stat('مجموع خرج', _expense, AppTheme.danger)),
                          ],
                        ),
                        const Divider(height: 24),
                        _stat('موجودی نهایی', _income - _expense, AppTheme.primary, big: true),
                      ],
                    ),
                  ),
                ),
                if (_txs.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('نمودار دخل و خرج', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 180,
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: (_income > _expense ? _income : _expense) * 1.2 + 1,
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                titlesData: FlTitlesData(
                                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false, reservedSize: 0)),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (v, _) => Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(v == 0 ? 'دخل' : 'خرج', style: const TextStyle(fontSize: 12)),
                                      ),
                                    ),
                                  ),
                                ),
                                barGroups: [
                                  BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: _income, color: Colors.blue, width: 34, borderRadius: BorderRadius.circular(6))]),
                                  BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: _expense, color: AppTheme.danger, width: 34, borderRadius: BorderRadius.circular(6))]),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text('تراکنش‌ها', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                if (_txs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('هنوز تراکنشی ثبت نشده است.')),
                  )
                else
                  ..._txs.map((t) {
                    final isIncome = t.type == 'income';
                    return Card(
                      child: ListTile(
                        onTap: () => _openEditor(t),
                        leading: CircleAvatar(
                          backgroundColor: (isIncome ? Colors.blue : AppTheme.danger).withOpacity(0.12),
                          child: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward, color: isIncome ? Colors.blue : AppTheme.danger),
                        ),
                        title: Text(t.category, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${Jalali.format(t.date)}${t.note.isNotEmpty ? ' • ${t.note}' : ''}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${Jalali.formatNumber(t.amount)} تومان', style: TextStyle(color: isIncome ? Colors.blue : AppTheme.danger, fontWeight: FontWeight.bold, fontSize: 13)),
                                Text(isIncome ? 'درآمد' : 'هزینه', style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.grey),
                              onPressed: () async {
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (c) => AlertDialog(
                                    title: const Text('حذف تراکنش'),
                                    content: const Text('این تراکنش حذف شود؟'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('انصراف')),
                                      TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('حذف', style: TextStyle(color: AppTheme.danger))),
                                    ],
                                  ),
                                );
                                if (ok == true) _delete(t);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }

  Widget _stat(String title, double value, Color color, {bool big = false}) => Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(height: 4),
          FittedBox(
            child: Text('${Jalali.formatNumber(value)} تومان', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: big ? 20 : 15)),
          ),
        ],
      );
}

class TransactionEditor extends StatefulWidget {
  final Transaction? transaction;
  const TransactionEditor({super.key, this.transaction});
  @override
  State<TransactionEditor> createState() => _TransactionEditorState();
}

class _TransactionEditorState extends State<TransactionEditor> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amount;
  late TextEditingController _note;
  String _type = 'expense';
  String _category = 'غذا';
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    _amount = TextEditingController(text: t == null ? '' : t.amount.round().toString());
    _note = TextEditingController(text: t?.note ?? '');
    _type = t?.type ?? 'expense';
    _category = t?.category ?? 'غذا';
    _date = t?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amount.dispose(); _note.dispose();
    super.dispose();
  }

  List<String> get _cats => _type == 'income' ? _FinanceScreenState.incomeCats : _FinanceScreenState.expenseCats;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amount.text.replaceAll(',', '')) ?? 0;
    Navigator.pop(
      context,
      Transaction(
        id: widget.transaction?.id,
        type: _type,
        amount: amount,
        date: _date,
        category: _category,
        note: _note.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    if (!_cats.contains(_category)) _category = _cats.first;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 16),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.transaction == null ? 'تراکنش جدید' : 'ویرایش تراکنش', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'expense', label: Text('هزینه'), icon: Icon(Icons.remove_circle_outline)),
                  ButtonSegment(value: 'income', label: Text('درآمد'), icon: Icon(Icons.add_circle_outline)),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() {
                  _type = s.first;
                  _category = _cats.first;
                }),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'مبلغ (تومان)', prefixIcon: Icon(Icons.payments_outlined)),
                validator: (v) {
                  final n = double.tryParse((v ?? '').replaceAll(',', ''));
                  if (n == null || n <= 0) return 'مبلغ معتبر وارد کنید';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'دسته‌بندی', prefixIcon: Icon(Icons.category_outlined)),
                items: _cats.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () async {
                  final picked = await pickJalaliDateTime(context, _date);
                  if (picked != null) setState(() => _date = picked);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
                  child: Row(
                    children: [
                      const Icon(Icons.event, color: AppTheme.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text('تاریخ: ${Jalali.format(_date)}')),
                      const Icon(Icons.edit_calendar, size: 18, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _note,
                decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)', prefixIcon: Icon(Icons.notes)),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('ذخیره')),
            ],
          ),
        ),
      ),
    );
  }
}
