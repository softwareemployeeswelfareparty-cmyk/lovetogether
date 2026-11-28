class ExpenseModel {
  final String id;
  final String pairId;
  final String title;
  final double amount;
  final String paidByUserId;
  final String paidByName;
  final String category;
  final DateTime createdAt;

  ExpenseModel({
    required this.id,
    required this.pairId,
    required this.title,
    required this.amount,
    required this.paidByUserId,
    required this.paidByName,
    this.category = 'General',
    required this.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as String,
      pairId: json['pair_id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      paidByUserId: json['paid_by_user_id'] as String,
      paidByName: json['paid_by_name'] as String? ?? 'Partner',
      category: json['category'] as String? ?? 'General',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }
}

class SharedListItemModel {
  final String id;
  final String pairId;
  final String title;
  final String listType; // 'groceries', 'movies', 'places', 'gifts'
  final bool isDone;
  final DateTime createdAt;

  SharedListItemModel({
    required this.id,
    required this.pairId,
    required this.title,
    required this.listType,
    this.isDone = false,
    required this.createdAt,
  });

  SharedListItemModel copyWith({bool? isDone}) {
    return SharedListItemModel(
      id: id,
      pairId: pairId,
      title: title,
      listType: listType,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt,
    );
  }
}
