import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EditPlayerScreen extends StatefulWidget {
  const EditPlayerScreen({
    super.key,
    required this.apiService,
    required this.player,
  });

  final ApiService apiService;
  final Map<String, dynamic> player;

  @override
  State<EditPlayerScreen> createState() => _EditPlayerScreenState();
}

class _EditPlayerScreenState extends State<EditPlayerScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  final _newPasswordController = TextEditingController();
  bool _loading = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.player['player_name']?.toString() ?? '');
    _usernameController = TextEditingController(text: widget.player['username']?.toString() ?? '');
  }

  Future<void> _save() async {
    setState(() {
      _loading = true;
      _message = '';
    });

    final result = await widget.apiService.playersUpdate(
      playerId: int.parse(widget.player['player_id'].toString()),
      playerName: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      newPassword: _newPasswordController.text.trim().isEmpty ? null : _newPasswordController.text,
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
      appBar: AppBar(title: const Text('Edit Player')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Player Name'),
            ),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            TextField(
              controller: _newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password (optional)'),
            ),
            const SizedBox(height: 16),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _save, child: const Text('Save Changes')),
            Text(_message),
          ],
        ),
      ),
    );
  }
}
