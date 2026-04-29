import '../core/supabase_client.dart';

class TransactionRepository {
  Future<void> insert({
    required String userId,
    required double amount,
    required String description,
    String? categoryId,
    required String date,
  }) async {
    await supabase.from('transactions').insert({
      'user_id': userId,
      'amount': amount,
      'description': description,
      if (categoryId != null) 'category_id': categoryId,
      'type': 'expense',
      'date': date,
    });
  }
}
