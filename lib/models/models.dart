// مدل کارها و تسک‌ها (هم TaskItem و هم Todo برای هماهنگی سرویس‌ها)
class TaskItem {
  final int? id;
  final String title;
  final String? description;
  final bool isCompleted;
  final DateTime? dueDate;

  TaskItem({
    this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    this.dueDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'dueDate': dueDate?.toIso8601String(),
    };
  }

  factory TaskItem.fromMap(Map<String, dynamic> map) {
    return TaskItem(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      isCompleted: (map['isCompleted'] as int) == 1,
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate'] as String) : null,
    );
  }
}

class Todo {
  final int? id;
  final String title;
  final bool isCompleted;
  final String? dueDate;

  Todo({
    this.id,
    required this.title,
    this.isCompleted = false,
    this.dueDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted ? 1 : 0,
      'dueDate': dueDate,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'] as int?,
      title: map['title'] as String,
      isCompleted: (map['isCompleted'] as int) == 1,
      dueDate: map['dueDate'] as String?,
    );
  }
}

// مدل مقالات ترجمه‌شده و رشد فردی
class Article {
  final String id;
  final String title;
  final String content;
  final String category;
  final String? originalUrl;
  final String? summary;

  Article({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.originalUrl,
    this.summary,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category,
      'originalUrl': originalUrl,
      'summary': summary,
    };
  }

  factory Article.fromMap(Map<String, dynamic> map) {
    return Article(
      id: map['id']?.toString() ?? '',
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      category: map['category'] as String? ?? 'عمومی',
      originalUrl: map['originalUrl'] as String?,
      summary: map['summary'] as String?,
    );
  }
}

// مدل پروفایل کاربری برای محاسبه کالری
class UserProfile {
  final double weight; // وزن به کیلوگرم
  final double height; // قد به سانتی‌متر
  final int age; // سن
  final String gender; // 'male' یا 'female'
  final String activityLevel; // sedentary, light, moderate, active
  final double targetWeight; // وزن هدف

  UserProfile({
    required this.weight,
    required this.height,
    required this.age,
    this.gender = 'male',
    this.activityLevel = 'moderate',
    this.targetWeight = 70.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'weight': weight,
      'height': height,
      'age': age,
      'gender': gender,
      'activityLevel': activityLevel,
      'targetWeight': targetWeight,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      weight: (map['weight'] as num?)?.toDouble() ?? 70.0,
      height: (map['height'] as num?)?.toDouble() ?? 175.0,
      age: (map['age'] as num?)?.toInt() ?? 25,
      gender: map['gender'] as String? ?? 'male',
      activityLevel: map['activityLevel'] as String? ?? 'moderate',
      targetWeight: (map['targetWeight'] as num?)?.toDouble() ?? 70.0,
    );
  }
}

// مدل تراکنش‌های مالی
class Transaction {
  final int? id;
  final String title;
  final double amount;
  final bool isExpense;
  final String date;

  Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.isExpense,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'isExpense': isExpense ? 1 : 0,
      'date': date,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      isExpense: (map['isExpense'] as int) == 1,
      date: map['date'] as String,
    );
  }
}

// مدل وعده‌های غذایی و کالری
class Meal {
  final int? id;
  final String name;
  final int calories;
  final String date;

  Meal({
    this.id,
    required this.name,
    required this.calories,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'date': date,
    };
  }

  factory Meal.fromMap(Map<String, dynamic> map) {
    return Meal(
      id: map['id'] as int?,
      name: map['name'] as String,
      calories: map['calories'] as int,
      date: map['date'] as String,
    );
  }
}
