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
