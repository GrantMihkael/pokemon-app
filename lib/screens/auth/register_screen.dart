import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/session_manager.dart';
import '../../main.dart';
import '../../widgets/app_chrome.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.apiService});

  static const routeName = '/register';
  final ApiService apiService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String _message = '';

  Future<void> _continueAsGuest() async {
    const guestPlayerId = 1;
    await SessionManager.savePlayerId(guestPlayerId);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          apiService: widget.apiService,
          loggedInPlayerId: guestPlayerId,
        ),
      ),
      (route) => false,
    );
  }

  Future<void> _register() async {
    setState(() {
      _loading = true;
      _message = '';
    });

    final result = await widget.apiService.register(
      playerName: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      password: _passwordController.text,
    );

    setState(() {
      _loading = false;
      _message = result['message']?.toString() ?? '';
    });

    if (result['success'] == true && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Register')),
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
                        'Create New Trainer',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppPalette.deepTeal),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Register once, then explore all game features.'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Player Name'),
                    ),
                    const SizedBox(height: 10),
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
                        : ElevatedButton(onPressed: _register, child: const Text('Register')),
                    TextButton(
                      onPressed: _continueAsGuest,
                      child: const Text('Continue as Guest (Test)'),
                    ),
                    if (_message.isNotEmpty) Text(_message),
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
