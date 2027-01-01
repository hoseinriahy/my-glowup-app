import '../models/models.dart';

class Meal {
  final String name;
  final String mealType;
  final double calories;
  final double protein;
  final List<String> ingredients;
  final List<String> tags;
  const Meal({required this.name, required this.mealType, required this.calories, required this.protein, required this.ingredients, required this.tags});
}

class MealService {
  static const List<Meal> all = [
    Meal(name: 'املت گوجه با نان سبوس‌دار', mealType: 'صبحانه', calories: 320, protein: 18, ingredients: ['۲ تخم‌مرغ', '۱ گوجه', '۲ برش نان سبوس‌دار', 'کمی روغن زیتون'], tags: ['عادی', 'گیاهخواری', 'کم‌کربوهیدرات']),
    Meal(name: 'جو دوسر با شیر و موز', mealType: 'صبحانه', calories: 380, protein: 14, ingredients: ['نصف پیمانه جو دوسر', '۱ لیوان شیر', '۱ موز', 'کمی دارچین'], tags: ['عادی', 'گیاهخواری']),
    Meal(name: 'ماست چکیده با خیار و گردو', mealType: 'صبحانه', calories: 260, protein: 20, ingredients: ['۲۰۰ گرم ماست چکیده', '۱ خیار', '۵ مغز گردو'], tags: ['عادی', 'گیاهخواری', 'کم‌کربوهیدرات', 'بدون گلوتن']),
    Meal(name: 'سینه مرغ گریل با سالاد', mealType: 'ناهار', calories: 450, protein: 45, ingredients: ['۱۵۰ گرم سینه مرغ', 'سالاد فصل', '۱ قاشق روغن زیتون', 'لیمو'], tags: ['عادی', 'کم‌کربوهیدرات', 'بدون گلوتن']),
    Meal(name: 'عدس‌پلو با سالاد', mealType: 'ناهار', calories: 520, protein: 20, ingredients: ['۱ پیمانه برنج', 'نصف پیمانه عدس', 'سالاد شیرازی'], tags: ['عادی', 'گیاهخواری', 'بدون گلوتن']),
    Meal(name: 'خوراک لوبیا با نان', mealType: 'ناهار', calories: 480, protein: 22, ingredients: ['۱ پیمانه لوبیا پخته', '۱ قاشق رب', 'نان سبوس‌دار', 'ادویه'], tags: ['عادی', 'گیاهخواری', 'بدون گلوتن']),
    Meal(name: 'ماهی قزل‌آلا با سبزیجات بخارپز', mealType: 'شام', calories: 400, protein: 38, ingredients: ['۱۵۰ گرم ماهی', 'بروکلی', 'هویج', 'لیمو'], tags: ['عادی', 'کم‌کربوهیدرات', 'بدون گلوتن']),
    Meal(name: 'سوپ سبزیجات', mealType: 'شام', calories: 220, protein: 8, ingredients: ['سبزیجات فصل', '۱ عدد سیب‌زمینی', 'کمی روغن زیتون'], tags: ['عادی', 'گیاهخواری', 'بدون گلوتن']),
    Meal(name: 'تخم‌مرغ آب‌پز و سالاد', mealType: 'شام', calories: 280, protein: 20, ingredients: ['۲ تخم‌مرغ آب‌پز', 'سالاد', 'خیار', 'گوجه'], tags: ['عادی', 'گیاهخواری', 'کم‌کربوهیدرات', 'بدون گلوتن']),
    Meal(name: 'سیب و بادام', mealType: 'میان‌وعده', calories: 180, protein: 5, ingredients: ['۱ سیب', '۱۰ عدد بادام'], tags: ['عادی', 'گیاهخواری', 'کم‌کربوهیدرات', 'بدون گلوتن']),
    Meal(name: 'شیر و خرما', mealType: 'میان‌وعده', calories: 200, protein: 9, ingredients: ['۱ لیوان شیر', '۲ عدد خرما'], tags: ['عادی', 'گیاهخواری', 'بدون گلوتن']),
    Meal(name: 'نان و پنیر و گردو', mealType: 'میان‌وعده', calories: 240, protein: 12, ingredients: ['۲ برش نان سبوس‌دار', '۳۰ گرم پنیر', '۳ مغز گردو'], tags: ['عادی', 'گیاهخواری']),
  ];

  /// پیشنهاد وعده‌ها بر اساس کالری باقی‌مانده، رژیم و سلیقه کاربر
  static List<Meal> suggest({required double remaining, required UserProfile profile, int count = 4}) {
    final rem = remaining <= 0 ? 300.0 : remaining;
    final diet = profile.diet;
    final taste = profile.taste.trim();
    final filtered = all.where((m) {
      final dietOk = diet == 'عادی' || m.tags.contains(diet);
      final tasteOk = taste.isEmpty || m.name.contains(taste) || m.ingredients.any((i) => i.contains(taste)) || m.tags.contains(taste);
      return dietOk && tasteOk;
    }).toList();
    final pool = filtered.isEmpty ? List<Meal>.from(all) : filtered;
    pool.sort((a, b) => (a.calories - rem / 3).abs().compareTo((b.calories - rem / 3).abs()));
    return pool.take(count).toList();
  }
}
