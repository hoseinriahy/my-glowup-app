class TaskItem {
  int? id;
  String title;
  String description;
  int priority; // 0 کم، 1 متوسط، 2 فوری
  DateTime dueAt;
  bool done;
  String category;

  TaskItem({
    this.id,
    required this.title,
    this.description = '',
    this.priority = 1,
    required this.dueAt,
    this.done = false,
    this.category = 'عمومی',
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'description': description,
        'priority': priority,
        'due_at': dueAt.millisecondsSinceEpoch,
        'done': done ? 1 : 0,
        'category': category,
      };

  factory TaskItem.fromMap(Map<String, dynamic> m) => TaskItem(
        id: m['id'] as int?,
        title: m['title'] as String? ?? '',
        description: m['description'] as String? ?? '',
        priority: m['priority'] as int? ?? 1,
        dueAt: DateTime.fromMillisecondsSinceEpoch(m['due_at'] as int? ?? 0),
        done: (m['done'] as int? ?? 0) == 1,
        category: m['category'] as String? ?? 'عمومی',
      );
}

class Transaction {
  int? id;
  String type; // income | expense
  double amount; // تومان
  DateTime date;
  String category;
  String note;

  Transaction({
    this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.category,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'type': type,
        'amount': amount,
        'date': date.millisecondsSinceEpoch,
        'category': category,
        'note': note,
      };

  factory Transaction.fromMap(Map<String, dynamic> m) => Transaction(
        id: m['id'] as int?,
        type: m['type'] as String? ?? 'expense',
        amount: (m['amount'] as num?)?.toDouble() ?? 0,
        date: DateTime.fromMillisecondsSinceEpoch(m['date'] as int? ?? 0),
        category: m['category'] as String? ?? 'سایر',
        note: m['note'] as String? ?? '',
      );
}

class FoodEntry {
  int? id;
  String name;
  double calories;
  double protein;
  String mealType; // صبحانه، ناهار، شام، میان‌وعده
  DateTime date;

  FoodEntry({
    this.id,
    required this.name,
    required this.calories,
    this.protein = 0,
    required this.mealType,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'calories': calories,
        'protein': protein,
        'meal_type': mealType,
        'date': date.millisecondsSinceEpoch,
      };

  factory FoodEntry.fromMap(Map<String, dynamic> m) => FoodEntry(
        id: m['id'] as int?,
        name: m['name'] as String? ?? '',
        calories: (m['calories'] as num?)?.toDouble() ?? 0,
        protein: (m['protein'] as num?)?.toDouble() ?? 0,
        mealType: m['meal_type'] as String? ?? 'ناهار',
        date: DateTime.fromMillisecondsSinceEpoch(m['date'] as int? ?? 0),
      );
}

class Article {
  int? id;
  String title;
  String summary;
  String persianSummary;
  String source;
  String url;
  String topic;
  DateTime publishedAt;
  bool bookmarked;

  Article({
    this.id,
    required this.title,
    required this.summary,
    required this.persianSummary,
    required this.source,
    required this.url,
    required this.topic,
    required this.publishedAt,
    this.bookmarked = false,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'summary': summary,
        'persian_summary': persianSummary,
        'source': source,
        'url': url,
        'topic': topic,
        'published_at': publishedAt.millisecondsSinceEpoch,
        'bookmarked': bookmarked ? 1 : 0,
      };

  factory Article.fromMap(Map<String, dynamic> m) => Article(
        id: m['id'] as int?,
        title: m['title'] as String? ?? '',
        summary: m['summary'] as String? ?? '',
        persianSummary: m['persian_summary'] as String? ?? '',
        source: m['source'] as String? ?? '',
        url: m['url'] as String? ?? '',
        topic: m['topic'] as String? ?? '',
        publishedAt: DateTime.fromMillisecondsSinceEpoch(m['published_at'] as int? ?? 0),
        bookmarked: (m['bookmarked'] as int? ?? 0) == 1,
      );
}

class UserProfile {
  int? id;
  int age;
  double height; // cm
  double weight; // kg
  double targetWeight; // kg
  String gender; // male | female
  double activity; // 1.2 .. 1.9
  double deficit; // کسری کالری روزانه
  String diet; // عادی، گیاهخواری، کم‌کربوهیدرات، بدون گلوتن
  String taste; // سلیقه غذایی

  UserProfile({
    this.id = 1,
    this.age = 30,
    this.height = 170,
    this.weight = 75,
    this.targetWeight = 70,
    this.gender = 'male',
    this.activity = 1.375,
    this.deficit = 500,
    this.diet = 'عادی',
    this.taste = '',
  });

  double get bmr {
    // Mifflin-St Jeor
    final base = 10 * weight + 6.25 * height - 5 * age;
    return gender == 'male' ? base + 5 : base - 161;
  }

  double get tdee => bmr * activity;
  double get dailyTarget => (tdee - deficit).clamp(1000, 5000).toDouble();

  Map<String, dynamic> toMap() => {
        'id': id ?? 1,
        'age': age,
        'height': height,
        'weight': weight,
        'target_weight': targetWeight,
        'gender': gender,
        'activity': activity,
        'deficit': deficit,
        'diet': diet,
        'taste': taste,
      };

  factory UserProfile.fromMap(Map<String, dynamic> m) => UserProfile(
        id: m['id'] as int? ?? 1,
        age: m['age'] as int? ?? 30,
        height: (m['height'] as num?)?.toDouble() ?? 170,
        weight: (m['weight'] as num?)?.toDouble() ?? 75,
        targetWeight: (m['target_weight'] as num?)?.toDouble() ?? 70,
        gender: m['gender'] as String? ?? 'male',
        activity: (m['activity'] as num?)?.toDouble() ?? 1.375,
        deficit: (m['deficit'] as num?)?.toDouble() ?? 500,
        diet: m['diet'] as String? ?? 'عادی',
        taste: m['taste'] as String? ?? '',
      );
}
