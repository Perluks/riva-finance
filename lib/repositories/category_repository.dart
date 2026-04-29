import '../core/supabase_client.dart';

class CategoryRepository {
  Future<String?> getCategoryId(String name) async {
    try {
      final row = await supabase
          .from('categories')
          .select('id')
          .eq('name', name)
          .maybeSingle();
      return row?['id'] as String?;
    } catch (_) {
      return null;
    }
  }
}
