import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class KalenderHijriyahPage extends StatefulWidget {
  const KalenderHijriyahPage({Key? key}) : super(key: key);

  @override
  State<KalenderHijriyahPage> createState() => _KalenderHijriyahPageState();
}

class _KalenderHijriyahPageState extends State<KalenderHijriyahPage> {
  late DateTime _selectedDay;
  late DateTime _focusedDay;

  Map<String, dynamic>? _hijriDateData;
  bool _isLoading = false;
  String _errorMsg = '';

  // Data acara Islam (statis), bisa dikembangkan dengan ambil dari server/JSON
  final Map<DateTime, List<String>> _events = {
    DateTime(2025, 4, 21): ['Nuzulul Quran'], // contoh tanggal
    DateTime(2025, 5, 1): ['Hari Raya Idul Fitri'],
    DateTime(2025, 7, 8): ['Hari Arafah'],
    // Tambah acara lain sesuai kebutuhan
  };

  List<String> _selectedEvents = [];

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _focusedDay = DateTime.now();
    _fetchHijriDate(_selectedDay);
    _selectedEvents = _getEventsForDay(_selectedDay);
  }

  Future<void> _fetchHijriDate(DateTime date) async {
    setState(() {
      _isLoading = true;
      _errorMsg = '';
      _hijriDateData = null;
    });

    final formattedDate = "${date.day}-${date.month}-${date.year}";
    final url = Uri.parse('https://api.aladhan.com/v1/gToH?date=$formattedDate');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['code'] == 200) {
          setState(() {
            _hijriDateData = jsonResponse['data']['hijri'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMsg = "Gagal memuat data Hijriyah";
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMsg = "Error jaringan: ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMsg = "Terjadi kesalahan: $e";
        _isLoading = false;
      });
    }
  }

  List<String> _getEventsForDay(DateTime day) {
    // Hilangkan jam, menit, detik untuk konsistensi key map
    final dt = DateTime(day.year, day.month, day.day);
    return _events[dt] ?? [];
  }

  Widget _buildHijriInfo() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMsg.isNotEmpty) {
      return Center(child: Text(_errorMsg, style: const TextStyle(color: Colors.red)));
    }
    if (_hijriDateData == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        const Text(
          "Tanggal Hijriyah",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          "${_hijriDateData!['day']} ${_hijriDateData!['month']['en']} ${_hijriDateData!['year']} H",
          style: const TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 4),
        Text(
          "Hari: ${_hijriDateData!['weekday']['en']}",
          style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Hijriyah'),
        backgroundColor: const Color(0xFF1AA260),
      ),
      body: Column(
        children: [
          TableCalendar<String>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: _getEventsForDay,
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Color(0xFF1AA260),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Colors.orange,
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: Colors.deepOrange,
                shape: BoxShape.circle,
              ),
            ),
            onDaySelected: (selectedDay, focusedDay) {
              if (!isSameDay(_selectedDay, selectedDay)) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                  _selectedEvents = _getEventsForDay(selectedDay);
                });
                _fetchHijriDate(selectedDay);
              }
            },
          ),

          const SizedBox(height: 16),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHijriInfo(),

                  const SizedBox(height: 20),

                  if (_selectedEvents.isNotEmpty) ...[
                    const Text(
                      "Acara Islam Hari Ini",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1AA260),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._selectedEvents.map(
                          (event) => ListTile(
                        leading: const Icon(Icons.event, color: Color(0xFF1AA260)),
                        title: Text(event,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            )),
                      ),
                    ),
                  ] else ...[
                    const Text(
                      "Tidak ada acara Islam hari ini.",
                      style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                    )
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
