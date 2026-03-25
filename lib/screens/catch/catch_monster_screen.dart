import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:torch_light/torch_light.dart';
import '../../services/api_service.dart';

class CatchMonsterScreen extends StatefulWidget {
  const CatchMonsterScreen({
    super.key,
    required this.apiService,
    required this.playerId,
  });

  final ApiService apiService;
  final int playerId;

  @override
  State<CatchMonsterScreen> createState() => _CatchMonsterScreenState();
}

class _CatchMonsterScreenState extends State<CatchMonsterScreen> {
  String _status = 'Press button to catch';
  bool _loading = false;
  final AudioPlayer _player = AudioPlayer();

  Future<Position?> _getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _status = 'Location service disabled');
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      setState(() => _status = 'Location permission denied');
      return null;
    }

    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<void> _playCatchEffects() async {
    await _player.play(
      UrlSource('https://cdn.pixabay.com/download/audio/2022/03/15/audio_c8c8a73467.mp3?filename=success-fanfare-trumpets-6185.mp3'),
    );

    try {
      await TorchLight.enableTorch();
      await Future.delayed(const Duration(seconds: 5));
      await TorchLight.disableTorch();
    } catch (_) {
      // Some devices do not support torch.
    }
  }

  Future<void> _catchMonster() async {
    setState(() {
      _loading = true;
      _status = 'Getting GPS location...';
    });

    final position = await _getLocation();
    if (position == null) {
      setState(() => _loading = false);
      return;
    }

    setState(() => _status = 'Checking nearby monsters...');

    final result = await widget.apiService.catchMonster(
      playerId: widget.playerId,
      latitude: position.latitude,
      longitude: position.longitude,
    );

    if (result['success'] == true && result['found'] == true) {
      await _playCatchEffects();
      setState(() {
        _status = 'Monster found: ${result['monster']['monster_name']}';
      });
    } else {
      setState(() {
        _status = result['message']?.toString() ?? 'No monster found';
      });
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catch Monster')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_status, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              _loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _catchMonster,
                      child: const Text('Catch Nearby Monster'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
