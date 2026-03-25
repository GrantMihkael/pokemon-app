import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EC2ControlScreen extends StatefulWidget {
  const EC2ControlScreen({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<EC2ControlScreen> createState() => _EC2ControlScreenState();
}

class _EC2ControlScreenState extends State<EC2ControlScreen> {
  String _state = 'unknown';
  String _message = '';
  bool _loading = false;

  bool get _configured => widget.apiService.isBaseUrlConfigured;

  Color _stateColor() {
    switch (_state.toLowerCase()) {
      case 'running':
        return Colors.green.shade700;
      case 'stopped':
        return Colors.red.shade700;
      case 'pending':
      case 'stopping':
        return Colors.orange.shade700;
      default:
        return Colors.blueGrey.shade700;
    }
  }

  @override
  void initState() {
    super.initState();
    if (_configured) {
      _refreshStatus();
    } else {
      _message = 'Set AppConfig.baseUrl first, then reopen this page.';
    }
  }

  Future<void> _refreshStatus() async {
    if (!_configured) {
      setState(() {
        _message = 'Set AppConfig.baseUrl first, then reopen this page.';
      });
      return;
    }

    setState(() => _loading = true);
    final result = await widget.apiService.ec2Status();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _state = result['instance_state']?.toString() ?? 'unknown';
      _message = result['message']?.toString() ?? (result['success'] == true ? 'Status loaded' : 'Failed to load status');
    });
  }

  Future<void> _start() async {
    if (!_configured) {
      setState(() {
        _message = 'Set AppConfig.baseUrl first, then reopen this page.';
      });
      return;
    }

    setState(() => _loading = true);
    final result = await widget.apiService.ec2Start();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _message = result['message']?.toString() ?? (result['success'] == true ? 'Start command sent' : 'Failed to start instance');
    });
    await _refreshStatus();
  }

  Future<void> _stop() async {
    if (!_configured) {
      setState(() {
        _message = 'Set AppConfig.baseUrl first, then reopen this page.';
      });
      return;
    }

    setState(() => _loading = true);
    final result = await widget.apiService.ec2Stop();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _message = result['message']?.toString() ?? (result['success'] == true ? 'Stop command sent' : 'Failed to stop instance');
    });
    await _refreshStatus();
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _stateColor();

    return Scaffold(
      appBar: AppBar(title: const Text('EC2 Control')),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blueGrey.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Instance Status',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _state.toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (!_configured)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: const Text(
                    'Backend URL is not configured. Open lib/config.dart and set AppConfig.baseUrl.',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                  ),
                ),
              if (!_configured) const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Actions',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    if (_loading)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      ElevatedButton.icon(
                        onPressed: _configured ? _start : null,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start Instance'),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _configured ? _stop : null,
                        icon: const Icon(Icons.stop_rounded),
                        label: const Text('Stop Instance'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _configured ? _refreshStatus : null,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh Status'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blueGrey.shade100),
                ),
                child: Text(
                  _message.isEmpty ? 'Waiting for action...' : _message,
                  style: TextStyle(
                    color: _message.toLowerCase().contains('failed') || _message.toLowerCase().contains('not configured')
                        ? Colors.red.shade700
                        : Colors.blueGrey.shade800,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
