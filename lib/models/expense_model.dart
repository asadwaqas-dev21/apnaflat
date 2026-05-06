enum ExpenseStatus { pending, approved, rejected }

enum ExpenseCategory {
  rent,
  electricity,
  water,
  internet,
  food,
  cleaning,
  other,
}

class ExpenseModel {
  final String id;
  final String title;
  final double amount;
  final String category;
  final bool isSettlement;
  final String description;
  final String paidByUserId;
  final DateTime createdAt;
  ExpenseStatus status;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    this.category = 'other',
    this.isSettlement = false,
    required this.description,
    required this.paidByUserId,
    required this.createdAt,
    this.status = ExpenseStatus.pending,
  });

  // This will be handled dynamically in provider/UI

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'category': category,
      'isSettlement': isSettlement,
      'description': description,
      'paidByUserId': paidByUserId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'status': status.name,
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map, String docId) {
    ExpenseStatus parseStatus(String? s) {
      if (s == 'approved') return ExpenseStatus.approved;
      if (s == 'rejected') return ExpenseStatus.rejected;
      return ExpenseStatus.pending;
    }

    return ExpenseModel(
      id: docId,
      title: map['title'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      category: map['category'] ?? 'other',
      isSettlement: map['isSettlement'] ?? false,
      description: map['description'] ?? '',
      paidByUserId: map['paidByUserId'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      status: parseStatus(map['status']),
    );
  }
}
