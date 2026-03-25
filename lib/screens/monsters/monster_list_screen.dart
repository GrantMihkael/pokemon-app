import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'edit_monster_screen.dart';
import 'add_monster_screen.dart';

class MonsterListScreen extends StatefulWidget {
  const MonsterListScreen({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<MonsterListScreen> createState() => _MonsterListScreenState();
}

class _MonsterListScreenState extends State<MonsterListScreen> {
  bool _loading = true;
  List<dynamic> _monsters = [];
  String _message = '';

  @override
  void initState() {
    super.initState();
    _loadMonsters();
  }

  Future<void> _loadMonsters() async {
    setState(() => _loading = true);
    final result = await widget.apiService.monstersRead();
    setState(() {
      _loading = false;
      _monsters = (result['monsters'] as List<dynamic>?) ?? (result['data'] as List<dynamic>?) ?? [];
      _message = result['message']?.toString() ?? '';
    });
  }

  Future<void> _deleteMonster(int monsterId) async {
    final result = await widget.apiService.monstersDelete(monsterId: monsterId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message']?.toString() ?? 'Done')),
    );
    _loadMonsters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monster List'),
        actions: [
          IconButton(onPressed: _loadMonsters, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddMonsterScreen(apiService: widget.apiService)),
          );
          _loadMonsters();
        },
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _monsters.isEmpty
              ? Center(child: Text(_message.isEmpty ? 'No monsters found' : _message))
              : ListView.builder(
                  itemCount: _monsters.length,
                  itemBuilder: (context, index) {
                    final m = _monsters[index] as Map<String, dynamic>;
                    return ListTile(
                      title: Text(m['monster_name']?.toString() ?? ''),
                      subtitle: Text('Type: ${m['type']} | Radius: ${m['radius']}m'),
                      trailing: Wrap(
                        spacing: 8,
                        children: [
                          IconButton(
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditMonsterScreen(
                                    apiService: widget.apiService,
                                    monster: m,
                                  ),
                                ),
                              );
                              _loadMonsters();
                            },
                            icon: const Icon(Icons.edit),
                          ),
                          IconButton(
                            onPressed: () => _deleteMonster(int.parse(m['monster_id'].toString())),
                            icon: const Icon(Icons.delete),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
