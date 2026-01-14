import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';

// Pastikan import ini sesuai dengan lokasi file kamu
import 'features/auth/auth_screen.dart';
import 'features/pos/logic/cart_provider.dart';
import 'features/pos/ui/pos_screen.dart';
import 'features/pos/ui/laporan_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://kendonddsuurejlocvak.supabase.co',
    anonKey: 'sb_publishable_01zQZUzuyH4tB1KGmMp8tQ_rcpPu4wj',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Cashier',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Mendaftarkan Rute Navigasi
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthScreen(),
        '/login': (context) => const AuthScreen(),
        '/pos': (context) => const PosScreen(),
        '/laporan': (context) => const LaporanScreen(),
      },
    );
  }
}