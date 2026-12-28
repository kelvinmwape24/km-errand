import 'package:supabase_flutter/supabase_flutter.dart';

class RemoteService {
  static final supabase = Supabase.instance.client;

  static Future<void> createErrand({
    required String title,
    required String description,
    required String pickup,
    required String dropoff,
    required String route,
    required String size,
    required double price,
    required String budgetType,
  }) async {
    await supabase.from('errands').insert({
      'title': title,
      'description': description,
      'pickup': pickup,
      'dropoff': dropoff,
      'route': route,
      'size': size,
      'price': price,
      'budget_type': budgetType,
      'status': 'pending',
      'user_name': 'Student',
      'phone': '',
      'hostel': dropoff,
      'items': description,
    });
  }

  static Future<List<Map<String, dynamic>>> getErrands() async {
    final res = await supabase.from('errands').select().order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<void> updateStatus(String id, String status) async {
    await supabase.from('errands').update({'status': status}).eq('id', id);
  }
}
