import 'package:flutter/material.dart';
import 'hadits_list_page.dart';

class HaditsPage extends StatelessWidget {
  const HaditsPage({super.key});

  final List<Map<String, String>> kitabHadits = const [
    {"name": "Shahih Bukhari", "slug": "bukhari"},
    {"name": "Shahih Muslim", "slug": "muslim"},
    {"name": "Sunan Abu Dawud", "slug": "abudawud"},
    {"name": "Sunan Tirmidzi", "slug": "tirmidzi"},
    {"name": "Sunan Nasai", "slug": "nasai"},
    {"name": "Sunan Ibnu Majah", "slug": "ibnumajah"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kitab Hadits"),
        backgroundColor: const Color(0xFF1AA260),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: kitabHadits.length,
        itemBuilder: (context, index) {
          final kitab = kitabHadits[index];
          return Card(
            color: const Color(0xFF1AA260),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        HaditsListPage(slug: kitab['slug']!, title: kitab['name']!),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                child: Text(
                  kitab['name']!,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
