import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EditMonsterScreen extends StatefulWidget {
  const EditMonsterScreen({
    super.key,
    required this.apiService,
    required this.monster,
  });

  final ApiService apiService;
  final Map<String, dynamic> monster;

  @override
  State<EditMonsterScreen> createState() => _EditMonsterScreenState();
}

class _EditMonsterScreenState extends State<EditMonsterScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _typeController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;
  late final TextEditingController _radiusController;
  late final TextEditingController _pictureController;
  bool _loading = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.monster['monster_name']?.toString() ?? '');
    _typeController = TextEditingController(text: widget.monster['type']?.toString() ?? '');
    _latController = TextEditingController(text: widget.monster['latitude']?.toString() ?? '0');
    _lngController = TextEditingController(text: widget.monster['longitude']?.toString() ?? '0');
    _radiusController = TextEditingController(text: widget.monster['radius']?.toString() ?? '0');
    _pictureController = TextEditingController(text: widget.monster['picture']?.toString() ?? '');
  }

  Future<void> _save() async {
    setState(() {
      _loading = true;
      _message = '';
    });

    final result = await widget.apiService.monstersUpdate(
      monsterId: int.parse(widget.monster['monster_id'].toString()),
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
      appBar: AppBar(title: const Text('Edit Monster')),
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
                : ElevatedButton(onPressed: _save, child: const Text('Save Changes')),
            Text(_message),
          ],
        ),
      ),
    );
  }
}
