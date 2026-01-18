import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HaditsListPage extends StatefulWidget {
  final String slug;
  final String title;

  const HaditsListPage({super.key, required this.slug, required this.title});

  @override
  State<HaditsListPage> createState() => _HaditsListPageState();
}

class _HaditsListPageState extends State<HaditsListPage> {
  List<dynamic> haditsList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchHadits();
  }

  Future<void> fetchHadits() async {
    final url = Uri.parse("https://api.hadith.gading.dev/books/${widget.slug}?range=1-10");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        haditsList = data['data']['hadiths'];
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      throw Exception("Gagal memuat data hadits");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFF1AA260),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: haditsList.length,
        itemBuilder: (context, index) {
          final hadits = haditsList[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "No. ${hadits['number']}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(hadits['arab']),
                  const SizedBox(height: 8),
                  Text(
                    hadits['id'],
                    style: const TextStyle(color: Colors.black87),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
