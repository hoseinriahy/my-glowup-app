import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/jalali.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import '../services/meal_service.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});
  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  UserProfile _profile = UserProfile();
  List<FoodEntry> _foods = [];
  bool _loading = true;
  DateTime _day = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final db = DatabaseService.instance;
      final p = await db.getProfile();
      final f = await db.getFoods(_day);
      if (!mounted) return;
      setState(() { _profile = p; _foods = f; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMsg(context, 'خطا در بارگذاری اطلاعات تغذیه', error: true);
    }
  }

  double get _totalCal => _foods.fold(0, (s, f) => s + f.calories);
  double get _totalProtein => _foods.fold(0, (s, f) => s + f.protein);

  Future<void> _addFood([FoodEntry? entry, Meal? meal]) async {
    final result = await showModalBottomSheet<FoodEntry>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => FoodEditor(entry: entry, meal: meal, day: _day),
    );
    if (result == null) return;
    try {
      if (result.id == null) {
        await DatabaseService.instance.insertFood(result);
      } else {
        await DatabaseService.instance.updateFood(result);
      }
      await _load();
      if (mounted) showMsg(context, 'وعده ثبت شد');
    } catch (_) {
      if (mounted) showMsg(context, 'خطا در ذخیره وعده', error: true);
    }
  }

  Future<void> _deleteFood(FoodEntry f) async {
    try {
      await DatabaseService.instance.deleteFood(f.id!);
      await _load();
      if (mounted) showMsg(context, 'وعده حذف شد');
    } catch (_) {
      if (mounted) showMsg(context, 'خطا در حذف وعده', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final target = _profile.dailyTarget;
    final remaining = target - _totalCal;
    return Scaffold(
      appBar: AppBar(
        title: const Text('تغذیه و کالری'),
        bottom: TabBar(
          controller: _tab,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [Tab(text: 'امروز'), Tab(text: 'پیشنهاد غذا'), Tab(text: 'مشخصات من')],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addFood(),
        icon: const Icon(Icons.add),
        label: const Text('ثبت غذا'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tab,
              children: [
                _todayTab(target, remaining),
                _suggestTab(remaining),
                _profileTab(),
              ],
            ),
    );
  }

  Widget _todayTab(double target, double remaining) {
    final percent = target <= 0 ? 0.0 : (_totalCal / target).clamp(0.0, 1.0);
    return ListView(
      padding: const EdgeInsets.only(bottom: 90),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('کالری امروز', style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.bold)),
                    Text(Jalali.format(_day), style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 16,
                    backgroundColor: Colors.grey.shade200,
                    color: _totalCal > target ? AppTheme.danger : AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${Jalali.formatNumber(_totalCal)} / ${Jalali.formatNumber(target)} کالری', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      remaining >= 0 ? 'باقی‌مانده: ${Jalali.formatNumber(remaining)}' : 'اضافه: ${Jalali.formatNumber(-remaining)}',
                      style: TextStyle(color: remaining >= 0 ? AppTheme.primary : AppTheme.danger, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('پروتئین تقریبی: ${_totalProtein.round()} گرم', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ),
        if (_foods.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('امروز هنوز غذایی ثبت نشده است.')),
          )
        else
          ..._foods.map((f) => Card(
                child: ListTile(
                  onTap: () => _addFood(f),
                  leading: const CircleAvatar(backgroundColor: Color(0xFFE6F4EF), child: Icon(Icons.restaurant, color: AppTheme.primary)),
                  title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${f.mealType} • ${f.calories.round()} کالری'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.grey),
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('حذف غذا'),
                          content: Text('«${f.name}» حذف شود؟'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('انصراف')),
                            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('حذف', style: TextStyle(color: AppTheme.danger))),
                          ],
                        ),
                      );
                      if (ok == true) _deleteFood(f);
                    },
                  ),
                ),
              )),
      ],
    );
  }

  Widget _suggestTab(double remaining) {
    final meals = MealService.suggest(remaining: remaining, profile: _profile, count: 6);
    return ListView(
      padding: const EdgeInsets.only(bottom: 90),
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'پیشنهاد بر اساس ${Jalali.formatNumber(remaining > 0 ? remaining : 0)} کالری باقی‌مانده، رژیم «${_profile.diet}» و سلیقه شما:',
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
          ),
        ),
        ...meals.map((m) => Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                          child: Text('${m.calories.round()} کالری', style: const TextStyle(color: AppTheme.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${m.mealType} • پروتئین ${m.protein.round()} گرم', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    const SizedBox(height: 8),
                    Text('مواد لازم: ${m.ingredients.join('، ')}', style: const TextStyle(fontSize: 13, height: 1.6)),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () => _addFood(null, m),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('افزودن به وعده‌ها'),
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _profileTab() {
    return _ProfileForm(profile: _profile, onSaved: (p) async {
      try {
        await DatabaseService.instance.saveProfile(p);
        await _load();
        if (mounted) showMsg(context, 'مشخصات ذخیره شد');
      } catch (_) {
        if (mounted) showMsg(context, 'خطا در ذخیره مشخصات', error: true);
      }
    });
  }
}

class _ProfileForm extends StatefulWidget {
  final UserProfile profile;
  final ValueChanged<UserProfile> onSaved;
  const _ProfileForm({required this.profile, required this.onSaved});
  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _age, _height, _weight, _target, _taste;
  late String _gender, _diet;
  late double _activity, _deficit;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _age = TextEditingController(text: p.age.toString());
    _height = TextEditingController(text: p.height.toString());
    _weight = TextEditingController(text: p.weight.toString());
    _target = TextEditingController(text: p.targetWeight.toString());
    _taste = TextEditingController(text: p.taste);
    _gender = p.gender;
    _diet = p.diet;
    _activity = p.activity;
    _deficit = p.deficit;
  }

  @override
  void dispose() {
    _age.dispose(); _height.dispose(); _weight.dispose(); _target.dispose(); _taste.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final p = UserProfile(
      id: 1,
      age: int.tryParse(_age.text) ?? 30,
      height: double.tryParse(_height.text) ?? 170,
      weight: double.tryParse(_weight.text) ?? 75,
      targetWeight: double.tryParse(_target.text) ?? 70,
      gender: _gender,
      activity: _activity,
      deficit: _deficit,
      diet: _diet,
      taste: _taste.text.trim(),
    );
    widget.onSaved(p);
  }

  @override
  Widget build(BuildContext context) {
    final preview = UserProfile(
      age: int.tryParse(_age.text) ?? 30,
      height: double.tryParse(_height.text) ?? 170,
      weight: double.tryParse(_weight.text) ?? 75,
      targetWeight: double.tryParse(_target.text) ?? 70,
      gender: _gender,
      activity: _activity,
      deficit: _deficit,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: _numField(_age, 'سن', 'سال')),
                  const SizedBox(width: 8),
                  Expanded(child: _numField(_height, 'قد', 'سانتی‌متر')),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _numField(_weight, 'وزن فعلی', 'کیلوگرم')),
                  const SizedBox(width: 8),
                  Expanded(child: _numField(_target, 'وزن هدف', 'کیلوگرم')),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: const InputDecoration(labelText: 'جنسیت'),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('مرد')),
                  DropdownMenuItem(value: 'female', child: Text('زن')),
                ],
                onChanged: (v) => setState(() => _gender = v!),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<double>(
                value: _activity,
                decoration: const InputDecoration(labelText: 'سطح فعالیت روزانه'),
                items: const [
                  DropdownMenuItem(value: 1.2, child: Text('کم‌تحرک (بدون ورزش)')),
                  DropdownMenuItem(value: 1.375, child: Text('فعالیت سبک (۱-۳ روز ورزش)')),
                  DropdownMenuItem(value: 1.55, child: Text('فعالیت متوسط (۳-۵ روز ورزش)')),
                  DropdownMenuItem(value: 1.725, child: Text('فعالیت زیاد (۶-۷ روز ورزش)')),
                  DropdownMenuItem(value: 1.9, child: Text('ورزشکار حرفه‌ای')),
                ],
                onChanged: (v) => setState(() => _activity = v!),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<double>(
                value: _deficit,
                decoration: const InputDecoration(labelText: 'کسری کالری برای کاهش وزن'),
                items: const [
                  DropdownMenuItem(value: 0.0, child: Text('بدون کسری (حفظ وزن)')),
                  DropdownMenuItem(value: 250.0, child: Text('۲۵۰ کالری (کاهش آهسته)')),
                  DropdownMenuItem(value: 500.0, child: Text('۵۰۰ کالری (کاهش استاندارد)')),
                  DropdownMenuItem(value: 750.0, child: Text('۷۵۰ کالری (کاهش سریع‌تر)')),
                ],
                onChanged: (v) => setState(() => _deficit = v!),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _diet,
                decoration: const InputDecoration(labelText: 'رژیم غذایی'),
                items: const ['عادی', 'گیاهخواری', 'کم‌کربوهیدرات', 'بدون گلوتن']
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) => setState(() => _diet = v!),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _taste,
                decoration: const InputDecoration(labelText: 'سلیقه غذایی (مثلاً مرغ، ماهی، عدس)', prefixIcon: Icon(Icons.favorite_outline)),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFFE6F4EF), borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('نتیجه محاسبه', style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('BMR (سوخت‌وساز پایه): ${Jalali.formatNumber(preview.bmr)} کالری'),
                    Text('TDEE (نیاز روزانه): ${Jalali.formatNumber(preview.tdee)} کالری'),
                    Text('سقف کالری روزانه برای کاهش وزن: ${Jalali.formatNumber(preview.dailyTarget)} کالری', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary)),
                    const SizedBox(height: 8),
                    Text(
                      'هشدار: این اعداد تخمینی هستند و جایگزین نظر پزشک یا متخصص تغذیه نیستند. پیش از شروع رژیم با پزشک مشورت کنید.',
                      style: TextStyle(fontSize: 11, color: Colors.red.shade700, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('ذخیره مشخصات')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _numField(TextEditingController c, String label, String unit) => TextFormField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: '$label ($unit)'),
        onChanged: (_) => setState(() {}),
        validator: (v) {
          final n = double.tryParse((v ?? '').trim());
          if (n == null || n <= 0) return 'مقدار معتبر وارد کنید';
          return null;
        },
      );
}

class FoodEditor extends StatefulWidget {
  final FoodEntry? entry;
  final Meal? meal;
  final DateTime day;
  const FoodEditor({super.key, this.entry, this.meal, required this.day});
  @override
  State<FoodEditor> createState() => _FoodEditorState();
}

class _FoodEditorState extends State<FoodEditor> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name, _cal, _protein;
  late String _mealType;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    final m = widget.meal;
    _name = TextEditingController(text: e?.name ?? m?.name ?? '');
    _cal = TextEditingController(text: e != null ? e.calories.round().toString() : (m != null ? m.calories.round().toString() : ''));
    _protein = TextEditingController(text: e != null ? e.protein.round().toString() : (m != null ? m.protein.round().toString() : '0'));
    _mealType = e?.mealType ?? m?.mealType ?? 'ناهار';
  }

  @override
  void dispose() {
    _name.dispose(); _cal.dispose(); _protein.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final date = DateTime(widget.day.year, widget.day.month, widget.day.day, now.hour, now.minute);
    Navigator.pop(
      context,
      FoodEntry(
        id: widget.entry?.id,
        name: _name.text.trim(),
        calories: double.tryParse(_cal.text) ?? 0,
        protein: double.tryParse(_protein.text) ?? 0,
        mealType: _mealType,
        date: date,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 16),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.entry == null ? 'ثبت غذا' : 'ویرایش غذا', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'نام غذا'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'نام غذا را وارد کنید' : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cal,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'کالری'),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n < 0) return 'عدد معتبر';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _protein,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'پروتئین (گرم)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _mealType,
                decoration: const InputDecoration(labelText: 'نوع وعده'),
                items: const ['صبحانه', 'ناهار', 'شام', 'میان‌وعده']
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) => setState(() => _mealType = v!),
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
