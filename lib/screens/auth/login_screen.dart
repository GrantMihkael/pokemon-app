import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/session_manager.dart';
import '../../main.dart';
import '../../widgets/app_chrome.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String _message = '';

  Future<void> _continueAsGuest() async {
    const guestPlayerId = 1;
    await SessionManager.savePlayerId(guestPlayerId);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          apiService: widget.apiService,
          loggedInPlayerId: guestPlayerId,
        ),
      ),
    );
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _message = '';
    });

    final result = await widget.apiService.login(
      username: _usernameController.text.trim(),
      password: _passwordController.text,
    );

    setState(() {
      _loading = false;
      _message = result['message']?.toString() ?? '';
    });

    if (result['success'] == true) {
      final playerId = result['player']?['player_id'];
      if (playerId != null) {
        await SessionManager.savePlayerId(int.parse(playerId.toString()));
      }
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(
              apiService: widget.apiService,
              loggedInPlayerId: int.parse(playerId.toString()),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Login')),
      body: AtmosphereBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: SoftPanel(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Welcome Back, Trainer',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppPalette.deepTeal),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Sign in to continue your monster hunt.'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _usernameController,
                      decoration: const InputDecoration(labelText: 'Username'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                    ),
                    const SizedBox(height: 14),
                    _loading
                        ? const CircularProgressIndicator()
                        : ElevatedButton(onPressed: _login, child: const Text('Login')),
                    TextButton(
                      onPressed: _continueAsGuest,
                      child: const Text('Continue as Guest (Test)'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/register'),
                      child: const Text('No account? Register'),
                    ),
                    if (_message.isNotEmpty)
                      Text(_message, style: const TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
