import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

class JadwalSholatPage extends StatefulWidget {
  const JadwalSholatPage({Key? key}) : super(key: key);

  @override
  State<JadwalSholatPage> createState() => _JadwalSholatPageState();
}

class _JadwalSholatPageState extends State<JadwalSholatPage> {
  PrayerTimes? prayerTimes;
  String errorMsg = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPrayerTimes();
  }

  Future<void> _loadPrayerTimes() async {
    setState(() {
      isLoading = true;
      errorMsg = '';
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          errorMsg = 'Lokasi tidak aktif. Mohon aktifkan lokasi Anda.';
          isLoading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            errorMsg = 'Izin lokasi ditolak.';
            isLoading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          errorMsg =
          'Izin lokasi ditolak permanen. Aktifkan izin lokasi di pengaturan.';
          isLoading = false;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      final myCoordinates = Coordinates(position.latitude, position.longitude);

      // Parameter perhitungan sesuai Kemenag (manual)
      final params = CalculationParameters(
        fajrAngle: 20.0, // Sudut fajr Kemenag
        ishaAngle: 18.0, // Sudut isha Kemenag
        madhab: Madhab.shafi,
      );

      final now = DateTime.now();
      final dateComponents = DateComponents.from(now);

      final prayerTimesToday = PrayerTimes(myCoordinates, dateComponents, params);

      setState(() {
        prayerTimes = prayerTimesToday;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMsg = 'Terjadi kesalahan: $e';
        isLoading = false;
      });
    }
  }

  Widget _buildTimeRow(String name, DateTime? time) {
    final formattedTime =
    time != null ? DateFormat.Hm().format(time.toLocal()) : '-';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontSize: 18)),
          Text(
            formattedTime,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sholatTimes = {
      'Subuh': prayerTimes?.fajr,
      'Terbit': prayerTimes?.sunrise,
      'Dzuhur': prayerTimes?.dhuhr,
      'Ashar': prayerTimes?.asr,
      'Maghrib': prayerTimes?.maghrib,
      'Isya': prayerTimes?.isha,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Sholat Hari Ini'),
        backgroundColor: const Color(0xFF1AA260),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMsg.isNotEmpty
          ? Center(
        child: Text(
          errorMsg,
          style: const TextStyle(color: Colors.red),
          textAlign: TextAlign.center,
        ),
      )
          : ListView(
        children: [
          const SizedBox(height: 20),
          ...sholatTimes.entries
              .map((entry) => _buildTimeRow(entry.key, entry.value))
              .toList(),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Perbarui Lokasi & Jadwal'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1AA260),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _loadPrayerTimes,
            ),
          ),
        ],
      ),
    );
  }
}
