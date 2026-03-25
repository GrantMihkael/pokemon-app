import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AddMonsterScreen extends StatefulWidget {
  const AddMonsterScreen({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<AddMonsterScreen> createState() => _AddMonsterScreenState();
}

class _AddMonsterScreenState extends State<AddMonsterScreen> {
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  final _radiusController = TextEditingController();
  final _pictureController = TextEditingController();
  bool _loading = false;
  String _message = '';

  Future<void> _create() async {
    setState(() {
      _loading = true;
      _message = '';
    });

    final result = await widget.apiService.monstersCreate(
      monsterName: _nameController.text.trim(),
      type: _typeController.text.trim(),
      latitude: double.tryParse(_latController.text.trim()) ?? 0,
      longitude: double.tryParse(_lngController.text.trim()) ?? 0,
      radius: double.tryParse(_radiusController.text.trim()) ?? 0,
      picture: _pictureController.text.trim(),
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
      appBar: AppBar(title: const Text('Add Monster')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Monster Name')),
            TextField(controller: _typeController, decoration: const InputDecoration(labelText: 'Type')),
            TextField(controller: _latController, decoration: const InputDecoration(labelText: 'Latitude')),
            TextField(controller: _lngController, decoration: const InputDecoration(labelText: 'Longitude')),
            TextField(controller: _radiusController, decoration: const InputDecoration(labelText: 'Radius (meters)')),
            TextField(controller: _pictureController, decoration: const InputDecoration(labelText: 'Picture URL')),
            const SizedBox(height: 16),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _create, child: const Text('Create Monster')),
            Text(_message),
          ],
        ),
      ),
    );
  }
}
