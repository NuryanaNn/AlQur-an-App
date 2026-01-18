import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'alquran_detail_page.dart';

class AlQuranPage extends StatefulWidget {
  const AlQuranPage({super.key});

  @override
  State<AlQuranPage> createState() => _AlQuranPageState();
}

class _AlQuranPageState extends State<AlQuranPage> {
  List suratList = [];
  List filteredSuratList = [];
  bool isLoading = true;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchSuratList();
    _searchController.addListener(_filterSurat);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterSurat);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchSuratList() async {
    try {
      final response = await http.get(
        Uri.parse("https://api.alquran.cloud/v1/surah"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == "OK" && data['data'] != null) {
          setState(() {
            suratList = data['data'];
            filteredSuratList = data['data'];
            isLoading = false;
          });
        } else {
          throw Exception("Format data tidak sesuai");
        }
      } else {
        throw Exception("Gagal memuat daftar surat");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint("Error: $e");
    }
  }

  void _filterSurat() {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      setState(() {
        filteredSuratList = List.from(suratList);
      });
    } else {
      setState(() {
        filteredSuratList = suratList.where((surat) {
          final namaLatin = (surat['englishName'] ?? '').toLowerCase();
          final namaArab = (surat['name'] ?? '').toLowerCase();
          return namaLatin.contains(query) || namaArab.contains(query);
        }).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF1AA260), // hijau tua
            Color(0xFFA8E6CF), // hijau pastel lembut
            Colors.grey,      // putih
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.5, 1.0], // transisi halus
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Al Quran"),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            // Search bar putih
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Cari surat...",
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.80),
                  hintStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: const TextStyle(color: Colors.black),
                cursorColor: Colors.black,
              ),
            ),

            // List surat
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: filteredSuratList.isEmpty
                    ? const Center(
                  child: Text(
                    "Surat tidak ditemukan",
                    style: TextStyle(color: Colors.white70),
                  ),
                )
                    : ListView.builder(
                  itemCount: filteredSuratList.length,
                  itemBuilder: (context, index) {
                    final surat = filteredSuratList[index];
                    return Card(
                      color: Colors.white.withOpacity(0.80),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          "${surat['number']}. ${surat['englishName']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1AA260),
                            fontSize: 18,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              "${surat['name']} - Ayat: ${surat['numberOfAyahs']}",
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              surat['revelationType'] ?? '',
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AlQuranDetailPage(
                                surahNumber: surat['number'],
                                surahName: surat['englishName'],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
