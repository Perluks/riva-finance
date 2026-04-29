import 'package:supabase_flutter/supabase_flutter.dart';

// Shortcut to the Supabase client. Only valid after Supabase.initialize() in main().
SupabaseClient get supabase => Supabase.instance.client;
