import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  Map<String, dynamic>? profile;

  int totalBooking = 0;
  int totalUser = 0;
  int totalLayanan = 0;
  int bookingHariIni = 0;

  List<dynamic> latestBookings = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      final user = supabase.auth.currentUser;

      if (user != null) {
        profile = await supabase
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();
      }

      final bookings = await supabase
          .from('bookings')
          .select()
          .order('tanggal', ascending: false)
          .limit(5);

      final allBookings = await supabase.from('bookings').select();

      final users = await supabase.from('profiles').select();

      final layanan = await supabase.from('layanan').select();

      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

      bookingHariIni = allBookings.where((e) {
        return e['tanggal'].toString().startsWith(today);
      }).length;

      totalBooking = allBookings.length;
      totalUser = users.length;
      totalLayanan = layanan.length;
      latestBookings = bookings;

      loading = false;

      if (mounted) setState(() {});
    } catch (_) {
      loading = false;
      if (mounted) setState(() {});
    }
  }

  Widget statCard({
    required IconData icon,
    required String title,
    required int value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withOpacity(.12),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 8),
          Text(
            value.toString(),
            style: GoogleFonts.poppins(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget bookingItem(Map booking) {
    final tanggal = booking['tanggal']?.toString() ?? '-';

    final jam = booking['jam']?.toString() ?? '-';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.blue.withOpacity(.1),
            child: const Icon(Icons.person, color: Colors.blue),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking['nama'] ?? booking['nama_pelanggan'] ?? '-',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  booking['layanan']?.toString() ?? '-',
                  style: GoogleFonts.poppins(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                tanggal,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              Text(
                jam,
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  booking['status']?.toString() ?? '-',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final username = profile?['username'] ?? "Admin";

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Dashboard",
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 24),

          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 18,
              mainAxisSpacing: 18,
              mainAxisExtent: 195,
            ),
            children: [
              statCard(
                icon: Icons.people,
                title: "Total User",
                value: totalUser,
                color: Colors.green,
              ),
              statCard(
                icon: Icons.today,
                title: "Booking Hari Ini",
                value: bookingHariIni,
                color: Colors.red,
              ),
              statCard(
                icon: Icons.book_online,
                title: "Total Booking",
                value: totalBooking,
                color: Colors.blue,
              ),
              statCard(
                icon: Icons.content_cut,
                title: "Total Layanan",
                value: totalLayanan,
                color: Colors.orange,
              ),
            ],
          ),

          const SizedBox(height: 30),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Booking Terbaru",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                ...latestBookings.map((e) => bookingItem(e)).toList(),
              ],
            ),
          ),

          const SizedBox(height: 30),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Colors.blue.withOpacity(.12),
                  child: const Icon(
                    Icons.admin_panel_settings,
                    size: 34,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Selamat Datang, $username",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Dashboard ini digunakan untuk memantau statistik pengguna, booking, layanan, serta aktivitas booking terbaru secara realtime.",
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
