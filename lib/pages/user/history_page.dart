import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final Color primary = const Color(0xff2DB7F5);
  final supabase = Supabase.instance.client;

  late Future<List<dynamic>> historiesFuture;

  @override
  void initState() {
    super.initState();
    historiesFuture = getHistories();
  }

  Future<List<dynamic>> getHistories() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      return [];
    }

    final data = await supabase
        .from('bookings')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return data;
  }

  Future<void> cancelBooking(String bookingId) async {
    try {
      await supabase
          .from('bookings')
          .update({'status': 'Dibatalkan'})
          .eq('id', bookingId);

      setState(() {
        historiesFuture = getHistories();
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Booking berhasil dibatalkan")),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal membatalkan booking: $e")));
    }
  }

  String formatTanggal(dynamic tanggal) {
    if (tanggal == null) return "-";

    try {
      final date = DateTime.parse(tanggal.toString());
      return DateFormat('dd MMMM yyyy').format(date);
    } catch (e) {
      return tanggal.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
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
      body: FutureBuilder<List<dynamic>>(
        future: historiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xff2DB7F5)),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Gagal memuat riwayat",
                style: GoogleFonts.poppins(color: Colors.white),
              ),
            );
          }

          final histories = snapshot.data ?? [];

          if (histories.isEmpty) {
            return Center(
              child: Text(
                "Belum ada riwayat booking",
                style: GoogleFonts.poppins(color: Colors.white70),
              ),
            );
          }

          return ListView.builder(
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
                            item["layanan"] ?? "-",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        statusBadge(item["status"] ?? "Menunggu"),
                      ],
                    ),

                    const SizedBox(height: 16),

                    infoRow(
                      Icons.calendar_month,
                      "Tanggal",
                      formatTanggal(item["tanggal"]),
                    ),

                    infoRow(Icons.access_time, "Jam", item["jam"] ?? "-"),

                    infoRow(
                      Icons.person,
                      "Tukang Cukur",
                      item["tukang_cukur"] ?? "-",
                    ),

                    infoRow(Icons.home, "Tempat", item["tempat"] ?? "-"),

                    const SizedBox(height: 12),

                    if (item["status"] == "Menunggu")
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.close),
                          label: const Text("Batalkan Booking"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: const Text("Batalkan Booking"),
                                  content: const Text(
                                    "Yakin ingin membatalkan booking ini?",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context, false);
                                      },
                                      child: const Text("Tidak"),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(context, true);
                                      },
                                      child: const Text("Ya"),
                                    ),
                                  ],
                                );
                              },
                            );

                            if (confirm == true) {
                              await cancelBooking(item["id"]);
                            }
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget statusBadge(String status) {
    Color bgColor = primary.withOpacity(0.18);
    Color textColor = primary;

    if (status == "Selesai") {
      bgColor = Colors.green.withOpacity(0.18);
      textColor = Colors.greenAccent;
    } else if (status == "Dibatalkan") {
      bgColor = Colors.red.withOpacity(0.18);
      textColor = Colors.redAccent;
    } else if (status == "Diproses") {
      bgColor = Colors.orange.withOpacity(0.18);
      textColor = Colors.orangeAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: GoogleFonts.poppins(
          color: textColor,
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
