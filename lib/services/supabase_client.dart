import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static late final SupabaseClient client;

  static Future<void> init() async {
    await Supabase.initialize(
      url: 'https://rnxydsherhrkxujofunu.supabase.co',        
      anonKey: 'sb_publishable_mLTgid9ksjzFWHY0wiUj2A_vMVI9s9z', 
    );

    client = Supabase.instance.client;
  }
}

