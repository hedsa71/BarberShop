import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'admin_dashboard_page.dart';
import 'admin_booking_page.dart';
import 'admin_users_page.dart';
import 'admin_layanan_page.dart';
import 'admin_tukang_cukur_page.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final supabase = Supabase.instance.client;

  final Color primary = const Color(0xff2DB7F5);

  int selectedMenu = 0;

  int totalBooking = 0;
  int totalUser = 0;
  int totalLayanan = 0;
  int bookingHariIni = 0;

  bool loading = true;

  Future<void> loadDashboard() async {
    final booking = await supabase.from('bookings').select();

    final user = await supabase.from('profiles').select();

    final layanan = await supabase.from('layanan').select();

    totalBooking = booking.length;
    totalUser = user.length;
    totalLayanan = layanan.length;

    final today = DateTime.now().toIso8601String().split("T")[0];

    bookingHariIni = booking.where((e) {
      return e["tanggal"].toString().contains(today);
    }).length;

    loading = false;

    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Widget statisticCard({
    required IconData icon,
    required String title,
    required int value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        height: 130,
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(.15),
              child: Icon(icon, color: color),
            ),

            const Spacer(),

            Text(
              value.toString(),
              style: GoogleFonts.poppins(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(title, style: GoogleFonts.poppins(color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffBDBDBD),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth < 700) {
              return mobileLayout();
            }

            return desktopLayout();
          },
        ),
      ),
    );
  }

  // ================= MOBILE =================

  Widget mobileLayout() {
    return Column(
      children: [
        Container(
          height: 60,
          color: const Color(0xff303030),
          child: Center(
            child: Text(
              "ADMIN PANEL",
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ),

        Expanded(
          child: Padding(padding: const EdgeInsets.all(12), child: body()),
        ),

        Container(
          height: 68,
          color: const Color(0xff303030),
          child: Row(
            children: [
              navItem(Icons.home_outlined, "Beranda", 0),
              navItem(Icons.book_outlined, "Booking", 1),
              navItem(Icons.person_outline, "User", 2),
              navItem(Icons.content_cut, "Layanan", 3),
              navItem(Icons.person_pin_outlined, "Cukur", 4),
            ],
          ),
        ),
      ],
    );
  }

  Widget navItem(IconData icon, String label, int index) {
    final active = selectedMenu == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedMenu = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: active ? primary : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: active ? primary : Colors.white60),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: active ? primary : Colors.white60,
                  fontSize: 9,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= DESKTOP =================

  Widget desktopLayout() {
    return Row(
      children: [
        Container(
          width: 170,
          color: const Color(0xff303030),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                child: Row(
                  children: [
                    Icon(Icons.content_cut, color: primary, size: 22),

                    const SizedBox(width: 8),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "HAYVAN",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        Text(
                          "BARBER.ID",
                          style: GoogleFonts.poppins(
                            color: Colors.white54,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Divider(color: Colors.white12),

              sideBtn(Icons.home_outlined, "BERANDA", 0),

              sideBtn(Icons.book_outlined, "BOOKING", 1),

              sideBtn(Icons.person_outline, "USER", 2),

              sideBtn(Icons.content_cut, "LAYANAN", 3),

              sideBtn(Icons.person_pin_outlined, "TUKANG CUKUR", 4),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 16),
                child: IconButton(
                  onPressed: () async {
                    await supabase.auth.signOut();

                    if (!mounted) return;

                    Navigator.pushReplacementNamed(context, "/");
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: Column(
            children: [
              Container(
                height: 52,
                color: const Color(0xff303030),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Icon(
                        Icons.person_outline,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: body(),
                ),
              ),

              _buildFooter(),
            ],
          ),
        ),
      ],
    );
  }

  Widget sideBtn(IconData icon, String title, int index) {
    final active = selectedMenu == index;

    return InkWell(
      onTap: () {
        setState(() {
          selectedMenu = index;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: active ? Colors.white10 : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: active ? primary : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: active ? primary : Colors.white60),
            const SizedBox(width: 10),
            Text(
              title,
              style: GoogleFonts.poppins(
                color: active ? Colors.white : Colors.white60,
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      color: const Color(0xff1a1a1a),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Row(
        children: [
          _footerItem(
            Icons.location_on_outlined,
            "LOKASI",
            "Perumahan Baru, Bojong Roda,\nBogor, Jawa Barat 16420",
          ),
          const SizedBox(width: 32),
          _footerItem(
            Icons.access_time_outlined,
            "JAM BUKA",
            "09.00 – 20.00 WIB\nSenin sd. Ahad Hatli",
          ),
          const SizedBox(width: 32),
          _footerItem(Icons.phone_outlined, "HUBUNGI KAMI", "Other your rate"),
          const SizedBox(width: 32),
          _footerItem(Icons.tag, "FOLLOW US", "hayvanbarber.id"),
        ],
      ),
    );
  }

  Widget _footerItem(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.white38, size: 14),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                color: Colors.white38,
                fontSize: 8,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(color: Colors.white60, fontSize: 8),
            ),
          ],
        ),
      ],
    );
  }

  Widget body() {
    switch (selectedMenu) {
      case 0:
        return const AdminDashboardPage();

      case 1:
        return const AdminBookingPage();

      case 2:
        return const AdminUsersPage();

      case 3:
        return const AdminLayananPage();

      case 4:
        return const AdminTukangCukurPage();

      default:
        return const AdminDashboardPage();
    }
  }
}
