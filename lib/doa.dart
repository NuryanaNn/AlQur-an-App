import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'doa_detail.dart';

class DoaPage extends StatefulWidget {
  const DoaPage({super.key});

  @override
  State<DoaPage> createState() => _DoaPageState();
}

class _DoaPageState extends State<DoaPage> {
  List doaList = [];
  List filteredDoaList = [];
  bool isLoading = true;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchDoaList();
    _searchController.addListener(_filterDoa);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterDoa);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchDoaList() async {
    try {
      final response = await http.get(
        Uri.parse("https://doa-doa-api-ahmadramadhan.fly.dev/api"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          setState(() {
            doaList = data;
            filteredDoaList = data;
            isLoading = false;
          });
        } else {
          throw Exception("Format data tidak sesuai");
        }
      } else {
        throw Exception("Gagal memuat daftar doa");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint("Error: $e");
    }
  }

  void _filterDoa() {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      setState(() {
        filteredDoaList = List.from(doaList);
      });
    } else {
      setState(() {
        filteredDoaList = doaList.where((doa) {
          final doaName = (doa['doa'] ?? '').toLowerCase();
          final ayat = (doa['ayat'] ?? '').toLowerCase();
          return doaName.contains(query) || ayat.contains(query);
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
            Colors.grey,      // abu-abu lembut
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Daftar Doa"),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            // Search bar putih dengan styling sama seperti AlQuranPage
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Cari doa...",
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

            // Daftar doa
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: filteredDoaList.isEmpty
                    ? const Center(
                  child: Text(
                    "Doa tidak ditemukan",
                    style: TextStyle(color: Colors.white70),
                  ),
                )
                    : ListView.separated(
                  itemCount: filteredDoaList.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final doa = filteredDoaList[index];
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
                          doa['doa'] ?? '-',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1AA260),
                            fontSize: 18,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Text(
                              doa['ayat'] ?? '-',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                            if (doa['latin'] != null && (doa['latin'] as String).isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                doa['latin'],
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                        trailing: (doa['audio'] != null && (doa['audio'] as String).isNotEmpty)
                            ? const Icon(Icons.play_circle_fill, color: Color(0xFF1AA260))
                            : null,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DoaDetailPage(doa: doa),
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
