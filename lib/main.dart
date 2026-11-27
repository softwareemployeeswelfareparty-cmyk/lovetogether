import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'config/env.dart';
import 'data/data_sources/supabase_data_source.dart';
import 'data/repositories/app_repository.dart';
import 'data/repositories/auth_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set immersive edge-to-edge system UI styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  SupabaseClient? supabaseClient;
  // Initialize Supabase if credentials are provided
  if (!Env.supabaseUrl.contains('xyzcompany') && Env.supabaseAnonKey.length > 20) {
    try {
      await Supabase.initialize(
        url: Env.supabaseUrl,
        anonKey: Env.supabaseAnonKey,
      );
      supabaseClient = Supabase.instance.client;
    } catch (e) {
      debugPrint('Supabase initialization failed: $e');
    }
  }

  final authRepo = AuthRepository(client: supabaseClient);
  try {
    await authRepo.init();
  } catch (e) {
    debugPrint('AuthRepository init error: $e');
  }

  final appRepo = AppRepository(
    authRepo: authRepo,
    supabaseDataSource: supabaseClient != null ? SupabaseDataSource(client: supabaseClient) : null,
  );
  try {
    await appRepo.loadInitialData();
  } catch (e) {
    debugPrint('AppRepository loadInitialData error: $e');
  }

  runApp(LoveApp(
    authRepo: authRepo,
    appRepo: appRepo,
  ));
}
