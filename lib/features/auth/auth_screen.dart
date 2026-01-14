import 'package:flutter/material.dart';
import 'auth_service.dart';
import '../pos/ui/pos_screen.dart'; // Pastikan file ini sudah kamu buat sebelumnya

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService(); 
  bool _isLogin = true;

  void _handleSubmit() async {
    try {
      if (_isLogin) {
        // Proses Login
        await _authService.signIn(_emailController.text, _passwordController.text);
      } else {
        // Proses Daftar
        await _authService.signUp(_emailController.text, _passwordController.text);
      }
      
      if (!mounted) return;

      // JIKA BERHASIL, PINDAH KE HALAMAN KASIR (POS SCREEN)
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const PosScreen())
      );

    } catch (e) {
      if (!mounted) return;
      // Munculkan pesan jika gagal login/daftar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(_isLogin ? "Login Kasir" : "Daftar Akun Baru"),
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400), // Agar tidak terlalu lebar di tablet/web
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.storefront, size: 80, color: Colors.blue),
                const SizedBox(height: 20),
                Text(
                  _isLogin ? "Selamat Datang Kembali" : "Mulai Kelola Tokomu",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(_isLogin ? "MASUK SEKARANG" : "DAFTAR AKUN"),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => setState(() => _isLogin = !_isLogin),
                  child: Text(
                    _isLogin 
                    ? "Belum punya akun kasir? Daftar di sini" 
                    : "Sudah punya akun? Login saja",
                    style: const TextStyle(color: Colors.blueGrey),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}