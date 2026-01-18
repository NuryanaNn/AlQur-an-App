import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DzikirPage extends StatefulWidget {
  final String kategori;

  const DzikirPage({super.key, required this.kategori});

  @override
  State<DzikirPage> createState() => _DzikirPageState();
}

class _DzikirPageState extends State<DzikirPage> {
  List<dynamic> dzikirList = [];
  bool isLoading = true;
  String errorMsg = '';

  // Ganti dari late jadi langsung inisialisasi default
  String selectedKategori = 'semua';

  final List<String> kategoriOptions = [
    'semua',
    'pagi',
    'sore',
    'solat',
  ];

  @override
  void initState() {
    super.initState();
    selectedKategori = (widget.kategori.isNotEmpty ? widget.kategori : 'semua').toLowerCase();
    fetchDzikir();
  }


  Future<void> fetchDzikir() async {
    setState(() {
      isLoading = true;
      errorMsg = '';
    });

    try {
      final url = Uri.parse('https://muslim-api-three.vercel.app/v1/dzikir');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['data'] != null && data['data'] is List) {
          final kategoriLower = selectedKategori.toLowerCase().trim();

          List<dynamic> filtered;
          if (kategoriLower.isEmpty || kategoriLower == 'all' || kategoriLower == 'semua') {
            filtered = data['data'];
          } else {
            filtered = (data['data'] as List).where((item) {
              final type = (item['type'] ?? '').toString().toLowerCase();
              return type == kategoriLower;
            }).toList();
          }

          if (filtered.isEmpty) {
            setState(() {
              errorMsg = 'Dzikir dengan kategori "$selectedKategori" tidak ditemukan.';
              isLoading = false;
            });
          } else {
            setState(() {
              dzikirList = filtered;
              isLoading = false;
            });
          }
        } else {
          setState(() {
            errorMsg = 'Data dzikir tidak ditemukan';
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMsg = 'Gagal mengambil data dzikir (status code ${response.statusCode})';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMsg = 'Terjadi kesalahan: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleKategori = selectedKategori.isNotEmpty
        ? selectedKategori[0].toUpperCase() + selectedKategori.substring(1)
        : 'Semua';

    return Scaffold(
      appBar: AppBar(
        title: Text("Dzikir $titleKategori"),
        backgroundColor: const Color(0xFF1AA260),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1AA260), // hijau atas
              Colors.white, // putih bawah
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Combobox kategori
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: DropdownButtonFormField<String>(
                  value: selectedKategori,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  dropdownColor: Colors.white,
                  items: kategoriOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value[0].toUpperCase() + value.substring(1),
                        style: const TextStyle(color: Colors.black87),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null && newValue != selectedKategori) {
                      setState(() {
                        selectedKategori = newValue;
                        dzikirList = [];
                        errorMsg = '';
                        isLoading = true;
                      });
                      fetchDzikir();
                    }
                  },
                ),
              ),

              // Expanded untuk list
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : errorMsg.isNotEmpty
                    ? Center(
                  child: Text(
                    errorMsg,
                    style: const TextStyle(color: Colors.black87),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: dzikirList.length,
                  itemBuilder: (context, index) {
                    final dzikir = dzikirList[index];
                    return Card(
                      color: Colors.white.withOpacity(0.9),
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dzikir['type']?.toString().toUpperCase() ?? '',
                              style: const TextStyle(
                                color: Color(0xFF1AA260),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (dzikir['arab'] != null)
                              Text(
                                dzikir['arab'],
                                style: const TextStyle(
                                  fontSize: 24,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.right,
                                textDirection: TextDirection.rtl,
                              ),
                            const SizedBox(height: 8),
                            if (dzikir['indo'] != null)
                              Text(
                                dzikir['indo'],
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontStyle: FontStyle.italic,
                                  fontSize: 14,
                                ),
                              ),
                            const SizedBox(height: 8),
                            if (dzikir['ulang'] != null)
                              Text(
                                'Ulang: ${dzikir['ulang']}',
                                style: const TextStyle(color: Colors.black54),
                              ),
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
      ),
    );
  }
}
