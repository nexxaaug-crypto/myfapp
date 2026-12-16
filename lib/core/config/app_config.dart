import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  final String supabaseUrl;
  final String supabaseAnonKey;

  const AppConfig({required this.supabaseUrl, required this.supabaseAnonKey});

  factory AppConfig.fromDotEnv() {
    return AppConfig(
      supabaseUrl: dotenv.env['SUPABASE_URL']?.trim() ?? '',
      supabaseAnonKey: dotenv.env['SUPABASE_ANON_KEY']?.trim() ?? '',
    );
  }

  bool get hasSupabase => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
