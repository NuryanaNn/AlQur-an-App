import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class DoaDetailPage extends StatefulWidget {
  final Map<String, dynamic> doa;

  const DoaDetailPage({super.key, required this.doa});

  @override
  State<DoaDetailPage> createState() => _DoaDetailPageState();
}

class _DoaDetailPageState extends State<DoaDetailPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentPlayingUrl;

  void _playAudio(String url) async {
    if (_currentPlayingUrl == url) {
      await _audioPlayer.pause();
      setState(() => _currentPlayingUrl = null);
    } else {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(url));
      setState(() => _currentPlayingUrl = url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final doa = widget.doa;
    final audioUrl = doa['audio'];

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1AA260), Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,  // supaya scaffold jadi transparan
        appBar: AppBar(
          title: Text(doa['doa'] ?? 'Detail Doa'),
          backgroundColor: Colors.transparent,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              Text(
                doa['doa'] ?? '-',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                doa['ayat'] ?? '-',
                style: const TextStyle(
                  fontSize: 18,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                doa['latin'] ?? '',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Artinya:",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                doa['artinya'] ?? '-',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              if (audioUrl != null && audioUrl.isNotEmpty)
                IconButton(
                  icon: Icon(
                    _currentPlayingUrl == audioUrl
                        ? Icons.pause_circle
                        : Icons.play_circle,
                    color: Colors.deepPurple,
                    size: 48,
                  ),
                  onPressed: () => _playAudio(audioUrl),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
