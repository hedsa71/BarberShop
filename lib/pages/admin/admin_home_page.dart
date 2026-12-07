import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_booking_page.dart';
import 'admin_dashboard_page.dart';
import 'admin_layanan_page.dart';
import 'admin_tukang_cukur_page.dart';
import 'admin_users_page.dart';
import 'admin_widgets.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final supabase = Supabase.instance.client;

  final Color primary = AdminUi.primary;

  int selectedMenu = 0;

  static const List<({IconData icon, String mobile, String desktop})> _menus = [
    (icon: Icons.home_outlined, mobile: "Beranda", desktop: "BERANDA"),
    (icon: Icons.book_outlined, mobile: "Booking", desktop: "BOOKING"),
    (icon: Icons.person_outline, mobile: "User", desktop: "USER"),
    (icon: Icons.content_cut, mobile: "Layanan", desktop: "LAYANAN"),
    (icon: Icons.person_pin_outlined, mobile: "Cukur", desktop: "TUKANG CUKUR"),
  ];

  void _select(int index) {
    setState(() {
      selectedMenu = index;
    });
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
          width: double.infinity,
          color: AdminUi.dark,
          alignment: Alignment.center,
          child: Text(
            "ADMIN PANEL",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Padding(padding: const EdgeInsets.all(12), child: body()),
        ),
        Container(
          height: 68,
          color: AdminUi.dark,
          child: Row(
            children: [
              for (var i = 0; i < _menus.length; i++)
                navItem(_menus[i].icon, _menus[i].mobile, i),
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
        onTap: () => _select(index),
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
        _sidebar(),
        Expanded(
          child: Column(
            children: [
              _topBar(),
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

  Widget _sidebar() {
    return Container(
      width: 170,
      color: AdminUi.dark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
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
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 8),
          for (var i = 0; i < _menus.length; i++)
            sideBtn(_menus[i].icon, _menus[i].desktop, i),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 16),
            child: IconButton(
              tooltip: "Keluar",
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
    );
  }

  Widget _topBar() {
    return Container(
      height: 52,
      color: AdminUi.dark,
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
    );
  }

  Widget sideBtn(IconData icon, String title, int index) {
    final active = selectedMenu == index;

    return InkWell(
      onTap: () => _select(index),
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
      width: double.infinity,
      color: const Color(0xff1a1a1a),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Wrap(
        spacing: 32,
        runSpacing: 12,
        children: [
          _footerItem(
            Icons.location_on_outlined,
            "LOKASI",
            "Perumahan Baru, Bojong Roda,\nBogor, Jawa Barat 16420",
          ),
          _footerItem(
            Icons.access_time_outlined,
            "JAM BUKA",
            "10.00 – 21.00 WIB\nBuka Setiap Hari",
          ),
          _footerItem(Icons.phone_outlined, "HUBUNGI KAMI", "Other your rate"),
          _footerItem(Icons.tag, "FOLLOW US", "hayvanbarber.id"),
        ],
      ),
    );
  }

  Widget _footerItem(IconData icon, String title, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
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
