import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_widgets.dart';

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
      padding: const EdgeInsets.all(18),
      decoration: AdminUi.cardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminIconBadge(icon: icon, color: color, radius: 24),
          const Spacer(),
          Text(
            value.toString(),
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget bookingItem(Map booking) {
    final status = booking['status']?.toString() ?? '-';
    final color = AdminUi.statusColor(status);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const AdminIconBadge(icon: Icons.person, radius: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking['nama'] ?? booking['nama_pelanggan'] ?? '-',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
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
                booking['tanggal']?.toString() ?? '-',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                booking['jam']?.toString() ?? '-',
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _latestBookingsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AdminUi.cardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Booking Terbaru",
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (latestBookings.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  "Belum ada booking",
                  style: GoogleFonts.poppins(color: Colors.black54),
                ),
              ),
            )
          else
            ...latestBookings.asMap().entries.expand((entry) {
              return [
                if (entry.key > 0) const Divider(height: 1),
                bookingItem(entry.value),
              ];
            }),
        ],
      ),
    );
  }

  Widget _welcomeCard(String username) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: AdminUi.cardDecoration(radius: 18),
      child: Row(
        children: [
          const AdminIconBadge(icon: Icons.admin_panel_settings, radius: 32),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Selamat Datang, $username",
                  style: GoogleFonts.poppins(
                    fontSize: 17,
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
          const AdminPageHeader(title: "Dashboard"),
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              mainAxisExtent: 160,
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
          const SizedBox(height: 24),
          _latestBookingsCard(),
          const SizedBox(height: 24),
          _welcomeCard(username),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
