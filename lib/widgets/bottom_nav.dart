import 'package:flutter/material.dart';

import '../doa.dart';
import '../beranda.dart';
import '../alquran_page.dart';
import '../dzikir_page.dart';

class BottomNav extends StatefulWidget {
  const BottomNav({super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _navigateToDzikir() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DzikirPage(kategori: ''),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      BerandaPage(
        onNavigateToDoa: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const DoaPage()));
        },
        onNavigateToDzikir: _navigateToDzikir,
      ),
      const DoaPage(),
      const AlQuranPage(),
      Center(child: Text('Profil Page')),
    ];

    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Beranda"),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: "Doa"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Al Quran"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }
}
