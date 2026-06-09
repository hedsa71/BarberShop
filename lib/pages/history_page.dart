import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  final Color primary = const Color(0xff2DB7F5);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> histories = [
      {
        "layanan": "Hair Cut Dewasa",
        "tanggal": "20 Maret 2026",
        "jam": "13.00",
        "tukangCukur": "Giovanno",
        "status": "Menunggu",
      },
      {
        "layanan": "Curly Perm",
        "tanggal": "18 Maret 2026",
        "jam": "15.00",
        "tukangCukur": "Opung",
        "status": "Selesai",
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xff0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xff0D0D0D),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          "Riwayat Booking",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: histories.length,
        itemBuilder: (context, index) {
          final item = histories[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xff171717),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.content_cut, color: primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item["layanan"]!,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    statusBadge(item["status"]!),
                  ],
                ),

                const SizedBox(height: 16),

                infoRow(Icons.calendar_month, "Tanggal", item["tanggal"]!),
                infoRow(Icons.access_time, "Jam", item["jam"]!),
                infoRow(Icons.person, "Tukang Cukur", item["tukangCukur"]!),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget statusBadge(String status) {
    final bool selesai = status == "Selesai";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: selesai
            ? Colors.green.withOpacity(0.18)
            : primary.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: GoogleFonts.poppins(
          color: selesai ? Colors.greenAccent : primary,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 18),
          const SizedBox(width: 10),
          Text(
            "$title : ",
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 13),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
