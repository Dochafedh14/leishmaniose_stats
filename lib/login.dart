import 'package:flutter/material.dart';
import 'package:leishmaniose_stats/services/secure_storage_services.dart';
import 'package:leishmaniose_stats/services/supabase_services.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPersisted = false;
  bool _isLoading = false;
  bool _isObscured = true;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  /// Pre-fill the form if credentials were previously saved.
  Future<void> _loadSavedCredentials() async {
    final saved = await SharedPreferencesServices.persistLoginCredentials();
    final email = saved['email'] as String?;
    final password = saved['password'] as String?;
    if ((email ?? '').isNotEmpty && (password ?? '').isNotEmpty) {
      if (!mounted) return;
      setState(() {
        _emailController.text = email!;
        _passwordController.text = password!;
        _isPersisted = true;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn(String email, String password) async {
    setState(() => _isLoading = true);
    try {
      await SupabaseServices.signInWithEmail(email: email, password: password);

      // Save or clear credentials based on the "remember me" checkbox.
      if (_isPersisted) {
        await SharedPreferencesServices.saveLogin(email, password);
      } else {
        await SharedPreferencesServices.removeLogin();
      }

      // AuthGate reacts to the auth state change automatically — no manual
      // Navigator call needed here.
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur de connexion: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isObscured ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => _isObscured = !_isObscured),
                ),
              ),
              obscureText: _isObscured,
            ),
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentGeometry.centerLeft,
              child: Row(
                children: [
                  Checkbox(
                    value: _isPersisted,
                    onChanged: (value) =>
                        setState(() => _isPersisted = value ?? false),
                  ),
                  const Text('Se souvenir de moi'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading
                  ? null
                  : () => _signIn(
                      _emailController.text.trim(),
                      _passwordController.text,
                    ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Se connecter'),
            ),
          ],
        ),
      ),
    );
  }
}
