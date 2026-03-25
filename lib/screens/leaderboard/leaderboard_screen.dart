import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _loading = true;
  List<dynamic> _rows = [];
  String _message = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final result = await widget.apiService.leaderboard();
    setState(() {
      _loading = false;
      _rows = (result['leaderboard'] as List<dynamic>?) ?? (result['data'] as List<dynamic>?) ?? [];
      _message = result['message']?.toString() ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Top 10 Leaderboard')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _rows.isEmpty
              ? Center(child: Text(_message.isEmpty ? 'No records' : _message))
              : ListView.builder(
                  itemCount: _rows.length,
                  itemBuilder: (context, index) {
                    final row = _rows[index] as Map<String, dynamic>;
                    return ListTile(
                      leading: Text('#${row['rank']}'),
                      title: Text(row['player_name']?.toString() ?? ''),
                      trailing: Text('Catches: ${row['total_catches']}'),
                    );
                  },
                ),
    );
  }
}
