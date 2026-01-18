import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

class AlQuranDetailPage extends StatefulWidget {
  final int surahNumber;
  final String surahName;

  const AlQuranDetailPage({
    super.key,
    required this.surahNumber,
    required this.surahName,
  });

  @override
  State<AlQuranDetailPage> createState() => _AlQuranDetailPageState();
}

class _AlQuranDetailPageState extends State<AlQuranDetailPage> {
  List allAyatList = [];
  List ayatList = [];
  bool isLoading = true;
  final AudioPlayer _audioPlayer = AudioPlayer();
  int? _currentPlayingAyah;

  @override
  void initState() {
    super.initState();
    fetchSurahDetail();
  }

  Future<void> fetchSurahDetail() async {
    try {
      final arabicResponse = await http.get(
        Uri.parse("https://api.alquran.cloud/v1/surah/${widget.surahNumber}/ar.alafasy"),
      );
      final translationResponse = await http.get(
        Uri.parse("https://api.alquran.cloud/v1/surah/${widget.surahNumber}/id.indonesian"),
      );

      if (arabicResponse.statusCode == 200 && translationResponse.statusCode == 200) {
        final arabicData = json.decode(arabicResponse.body);
        final translationData = json.decode(translationResponse.body);

        if (arabicData['status'] == "OK" &&
            translationData['status'] == "OK" &&
            arabicData['data']?['ayahs'] != null &&
            translationData['data']?['ayahs'] != null) {

          final arabicAyahs = arabicData['data']['ayahs'];
          final translationAyahs = translationData['data']['ayahs'];

          final combined = [];
          for (int i = 0; i < arabicAyahs.length; i++) {
            combined.add({
              'text': arabicAyahs[i]['text'],
              'audio': arabicAyahs[i]['audio'],
              'numberInSurah': arabicAyahs[i]['numberInSurah'],
              'translation': translationAyahs[i]['text']
            });
          }

          setState(() {
            ayatList = combined;
            allAyatList = combined;
            isLoading = false;
          });
        } else {
          throw Exception("Format data tidak sesuai");
        }
      } else {
        throw Exception("Gagal memuat detail surat");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint("Error: $e");
    }
  }

  void _playAudio(String url, int ayahNumber) async {
    if (_currentPlayingAyah == ayahNumber) {
      await _audioPlayer.pause();
      setState(() {
        _currentPlayingAyah = null;
      });
    } else {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(url));
      setState(() {
        _currentPlayingAyah = ayahNumber;
      });
    }
  }

  void _filterAyat(String query) {
    final filtered = allAyatList.where((ayat) {
      final translation = (ayat['translation'] ?? '').toLowerCase();
      final number = (ayat['numberInSurah'] ?? '').toString();
      final searchLower = query.toLowerCase();
      return translation.contains(searchLower) || number.contains(searchLower);
    }).toList();

    setState(() {
      ayatList = filtered;
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF1AA260), // hijau tua
            Color(0xFFA8E6CF), // hijau pastel lembut
            Color(0xFFEFEFEF), // putih agak gelap (off-white)
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            widget.surahName,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : Column(
          children: [
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.80),
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                onChanged: _filterAyat,
                decoration: const InputDecoration(
                  icon: Icon(Icons.search, color: Colors.green),
                  hintText: "Cari ayat atau nomor...",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: ayatList.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final ayat = ayatList[index];
                  final ayahNumber = ayat['numberInSurah'];
                  final audioUrl = ayat['audio'];

                  return Card(
                    color: Colors.white.withOpacity(0.85),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Teks Arab
                          Text(
                            ayat['text'] ?? '',
                            style: const TextStyle(
                              fontSize: 22,
                              fontFamily: 'Amiri',
                              color: Colors.black,
                              height: 1.8,
                              shadows: [
                                Shadow(
                                  offset: Offset(1, 1),
                                  blurRadius: 2,
                                  color: Colors.black26,
                                ),
                              ],
                            ),
                            textAlign: TextAlign.right,
                          ),
                          const SizedBox(height: 8),
                          // Terjemahan
                          Text(
                            ayat['translation'] ?? '',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                              height: 1.6,
                            ),
                            textAlign: TextAlign.left,
                          ),
                          const SizedBox(height: 8),
                          // Info & Audio Button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Ayat $ayahNumber",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1AA260),
                                  fontSize: 16,
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  _currentPlayingAyah == ayahNumber
                                      ? Icons.pause_circle
                                      : Icons.play_circle,
                                  color: Colors.green,
                                  size: 36,
                                ),
                                onPressed: () => _playAudio(audioUrl, ayahNumber),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
