import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/supabase_client.dart';

class CategorySpending {
  final String name;
  final double total;

  const CategorySpending({required this.name, required this.total});
}

class TransactionModel {
  final String id;
  final double amount;
  final String description;
  final DateTime date;
  final String? categoryName;

  const TransactionModel({
    required this.id,
    required this.amount,
    required this.description,
    required this.date,
    this.categoryName,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    final category = map['categories'] as Map<String, dynamic>?;
    return TransactionModel(
      id: map['id'] as String,
      amount: (map['amount'] as num).toDouble(),
      description: (map['description'] as String?) ?? '',
      date: DateTime.parse(map['date'] as String),
      categoryName: category?['name'] as String?,
    );
  }
}

class DashboardData {
  final List<TransactionModel> transactions;
  final List<CategorySpending> categorySpending;
  final double totalExpenses;

  const DashboardData({
    required this.transactions,
    required this.categorySpending,
    required this.totalExpenses,
  });
}

Future<DashboardData> _fetchDashboard() async {
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) {
    return const DashboardData(
      transactions: [],
      categorySpending: [],
      totalExpenses: 0,
    );
  }

  final now = DateTime.now();
  final from = DateTime(now.year, now.month, 1);
  final to = DateTime(now.year, now.month + 1, 0);

  final fromStr = '${from.year}-${_pad(from.month)}-${_pad(from.day)}';
  final toStr = '${to.year}-${_pad(to.month)}-${_pad(to.day)}';

  // Filters (.eq, .gte, .lte) must precede transforms (.order) in postgrest v2.
  final data = await supabase
      .from('transactions')
      .select('*, categories(name)')
      .eq('user_id', userId)
      .eq('type', 'expense')
      .gte('date', fromStr)
      .lte('date', toStr)
      .order('date', ascending: false);

  final transactions = (data as List)
      .map((e) => TransactionModel.fromMap(e as Map<String, dynamic>))
      .toList();

  final catMap = <String, double>{};
  for (final t in transactions) {
    final cat = t.categoryName ?? 'Outro';
    catMap[cat] = (catMap[cat] ?? 0) + t.amount;
  }

  final categorySpending = catMap.entries
      .map((e) => CategorySpending(name: e.key, total: e.value))
      .toList()
    ..sort((a, b) => b.total.compareTo(a.total));

  final total = transactions.fold<double>(0, (s, t) => s + t.amount);

  return DashboardData(
    transactions: transactions,
    categorySpending: categorySpending,
    totalExpenses: total,
  );
}

String _pad(int n) => n.toString().padLeft(2, '0');

final dashboardProvider = FutureProvider.autoDispose<DashboardData>(
  (_) => _fetchDashboard(),
);
