import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

class IndonesianPhoneFormatter extends TextInputFormatter {
  final int maxDigits;
  IndonesianPhoneFormatter({this.maxDigits = 12});
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    String digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) digits = digits.substring(1);
    if (digits.startsWith('62')) digits = digits.substring(2);
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    String formatted = '+62 ';
    if (digits.length <= 3) {
      formatted += digits;
    } else if (digits.length <= 7) {
      formatted += '${digits.substring(0, 3)}-${digits.substring(3)}';
    } else {
      formatted +=
          '${digits.substring(0, 3)}-${digits.substring(3, 7)}-${digits.substring(7)}';
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDark = false;
  void _toggleTheme() => setState(() => _isDark = !_isDark);

  @override
  Widget build(BuildContext context) {
    final lightTheme = ThemeData(
      scaffoldBackgroundColor: const Color(0xFFEAE7DC),
      appBarTheme: AppBarTheme(
        color: const Color(0xFF2C2C2C),
        foregroundColor: Colors.white,
        titleTextStyle: GoogleFonts.bungee(fontSize: 20, color: Colors.white),
      ),
      textTheme:
          GoogleFonts.bungeeTextTheme(ThemeData.light().textTheme).apply(bodyColor: Colors.black87),
      listTileTheme: const ListTileThemeData(tileColor: Color(0xFFF5F3EE)),
    );

    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0A0F0A),
      appBarTheme: AppBarTheme(
        color: Colors.black,
        foregroundColor: Colors.greenAccent,
        titleTextStyle:
            GoogleFonts.bungee(fontSize: 20, color: Colors.greenAccent),
      ),
      textTheme:
          GoogleFonts.bungeeTextTheme(ThemeData.dark().textTheme).apply(bodyColor: Colors.greenAccent),
      listTileTheme:
          const ListTileThemeData(tileColor: Color(0xFF101710), iconColor: Colors.greenAccent),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDark ? darkTheme : lightTheme,
      home: DaftarKontakPage(
        toggleTheme: _toggleTheme,
        isDark: _isDark,
      ),
    );
  }
}

class DaftarKontakPage extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDark;
  const DaftarKontakPage(
      {super.key, required this.toggleTheme, required this.isDark});

  @override
  State<DaftarKontakPage> createState() => _DaftarKontakPageState();
}

class _DaftarKontakPageState extends State<DaftarKontakPage> {
  List<Map<String, dynamic>> kontak = [
    {"nama": "Jesi Avisenna (Programmer)", "nomor": "+62 812-3456-7890", "status": "Online", "warna": Colors.green},
    {"nama": "Agus (Tukang Galon)", "nomor": "+62 812-1111-2233", "status": "Offline", "warna": Colors.grey},
    {"nama": "Mamat (Batagor)", "nomor": "+62 813-8888-7777", "status": "Online", "warna": Colors.green},
    {"nama": "Tini (Warung Sembako)", "nomor": "+62 815-4444-5555", "status": "Away", "warna": Colors.orange},
    {"nama": "Rizal (Montir)", "nomor": "+62 812-3333-2222", "status": "Offline", "warna": Colors.grey},
    {"nama": "Wati (Laundry)", "nomor": "+62 813-6543-2100", "status": "Online", "warna": Colors.green},
    {"nama": "Fajar Prasetyo (Freelancer)", "nomor": "+62 857-9988-7766", "status": "Away", "warna": Colors.orange},
  ];
  String _sortBy = "nama";
  int? _pressedIndex;
  late Timer _statusTimer;

  @override
  void initState() {
    super.initState();
    _statusTimer = Timer.periodic(const Duration(seconds: 5), (_) => _acakStatus());
  }

  void _acakStatus() {
    final random = Random();
    const statusList = [
      {"text": "Online", "color": Colors.green},
      {"text": "Away", "color": Colors.orange},
      {"text": "Offline", "color": Colors.grey},
    ];
    setState(() {
      for (var c in kontak) {
        final pick = statusList[random.nextInt(statusList.length)];
        c["status"] = pick["text"];
        c["warna"] = pick["color"];
      }
    });
  }

  void _tambahKontak() {
    final namaController = TextEditingController();
    final nomorController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Tambah Kontak"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaController,
                decoration: const InputDecoration(labelText: "Nama Kontak"),
              ),
              TextField(
                controller: nomorController,
                keyboardType: TextInputType.number,
                inputFormatters: [IndonesianPhoneFormatter()],
                decoration: const InputDecoration(labelText: "Nomor Telepon"),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  kontak.add({
                    "nama": namaController.text,
                    "nomor": nomorController.text,
                    "status": "Online",
                    "warna": Colors.green,
                  });
                });
                Navigator.pop(context);
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  void _urutkanKontak() {
    if (_sortBy == "nama") {
      kontak.sort((a, b) => a['nama'].compareTo(b['nama']));
    } else {
      kontak.sort((a, b) => a['nomor'].compareTo(b['nomor']));
    }
  }

  void _ubahUrutan(String field) {
    setState(() {
      _sortBy = field;
      _urutkanKontak();
    });
  }

  void _hapusKontak(int index) {
    setState(() => kontak.removeAt(index));
  }

  void _bukaDetail(int index) async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailKontakPage(kontak: Map.from(kontak[index])),
      ),
    );
    if (hasil != null) {
      if (hasil['hapus'] == true) {
        _hapusKontak(index);
      } else {
        setState(() => kontak[index] = hasil);
      }
    }
  }

  @override
  void dispose() {
    _statusTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? Colors.greenAccent : Colors.black87;
    return Scaffold(
      appBar: AppBar(
        title: const Text("📟 Daftar Kontak CRT"),
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.toggleTheme,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort_by_alpha),
            onSelected: _ubahUrutan,
            itemBuilder: (context) => [
              CheckedPopupMenuItem(
                value: "nama",
                checked: _sortBy == "nama",
                child: const Text("Urutkan berdasarkan Nama"),
              ),
              CheckedPopupMenuItem(
                value: "nomor",
                checked: _sortBy == "nomor",
                child: const Text("Urutkan berdasarkan Nomor"),
              ),
            ],
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: kontak.length,
        itemBuilder: (context, index) {
          final data = kontak[index];
          final isPressed = _pressedIndex == index;
          return GestureDetector(
            onTapDown: (_) => setState(() => _pressedIndex = index),
            onTapCancel: () => setState(() => _pressedIndex = null),
            onTapUp: (_) {
              setState(() => _pressedIndex = null);
              _bukaDetail(index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              color: isPressed
                  ? (widget.isDark ? Colors.green.withOpacity(0.2) : Colors.black12)
                  : Colors.transparent,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              child: Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundColor:
                            widget.isDark ? Colors.white10 : Colors.black54,
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: data['warna'],
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(data['nama'],
                            style: GoogleFonts.bungee(
                                fontSize: 16, color: textColor)),
                        Text("${data['nomor']} • ${data['status']}",
                            style: GoogleFonts.bungee(
                                fontSize: 13, color: textColor.withOpacity(0.6))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambahKontak,
        backgroundColor: widget.isDark ? Colors.greenAccent : Colors.black,
        child: Icon(Icons.add, color: widget.isDark ? Colors.black : Colors.white),
      ),
    );
  }
}

class DetailKontakPage extends StatefulWidget {
  final Map<String, dynamic> kontak;
  const DetailKontakPage({super.key, required this.kontak});

  @override
  State<DetailKontakPage> createState() => _DetailKontakPageState();
}

class _DetailKontakPageState extends State<DetailKontakPage> {
  late TextEditingController _namaController;
  late TextEditingController _nomorController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.kontak['nama']);
    _nomorController = TextEditingController(text: widget.kontak['nomor']);
  }

  void _konfirmasiHapus() async {
    final hapus = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Kontak"),
        content: const Text("Anda yakin ingin menghapus kontak ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Tidak")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Ya"),
          ),
        ],
      ),
    );
    if (hapus == true) Navigator.pop(context, {"hapus": true});
  }

  void _panggilKontak() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PanggilanPage(
          nama: _namaController.text,
          nomor: _nomorController.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Detail Kontak", style: GoogleFonts.bungee())),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundColor: Colors.black54,
              child: Icon(Icons.person, color: Colors.white, size: 60),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: "Nama Kontak"),
              style: GoogleFonts.bungee(fontSize: 16),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _nomorController,
              keyboardType: TextInputType.number,
              inputFormatters: [IndonesianPhoneFormatter()],
              decoration: const InputDecoration(labelText: "Nomor Telepon"),
              style: GoogleFonts.bungee(fontSize: 16),
            ),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black87),
                  icon: const Icon(Icons.save),
                  label: Text("Simpan", style: GoogleFonts.bungee()),
                  onPressed: () {
                    Navigator.pop(context, {
                      "nama": _namaController.text,
                      "nomor": _nomorController.text,
                      "status": widget.kontak['status'],
                      "warna": widget.kontak['warna'],
                    });
                  },
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                  icon: const Icon(Icons.delete),
                  label: Text("Hapus", style: GoogleFonts.bungee()),
                  onPressed: _konfirmasiHapus,
                ),
                IconButton(
                  icon: const Icon(Icons.phone, color: Colors.green, size: 35),
                  onPressed: _panggilKontak,
                  tooltip: 'Panggil Kontak',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PanggilanPage extends StatefulWidget {
  final String nama;
  final String nomor;
  const PanggilanPage({super.key, required this.nama, required this.nomor});

  @override
  State<PanggilanPage> createState() => _PanggilanPageState();
}

class _PanggilanPageState extends State<PanggilanPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);
    _opacity = Tween(begin: 0.3, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tutupPanggilan() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 70,
              backgroundColor: Colors.white24,
              child: Icon(Icons.person, size: 70, color: Colors.white),
            ),
            const SizedBox(height: 30),
            Text(widget.nama,
                style: GoogleFonts.bungee(color: Colors.white, fontSize: 24)),
            const SizedBox(height: 6),
            Text(widget.nomor,
                style:
                    GoogleFonts.bungee(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 40),
            FadeTransition(
              opacity: _opacity,
              child: Text("Sedang Memanggil...",
                  style:
                      GoogleFonts.bungee(color: Colors.greenAccent, fontSize: 18)),
            ),
            const SizedBox(height: 60),
            ElevatedButton.icon(
              onPressed: _tutupPanggilan,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
              ),
              icon: const Icon(Icons.call_end, color: Colors.white),
              label: Text("Tutup Panggilan", style: GoogleFonts.bungee()),
            ),
          ],
        ),
      ),
    );
  }
}
