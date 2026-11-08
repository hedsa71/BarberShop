import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BookingSuccessPage extends StatelessWidget {
  const BookingSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xff2DB7F5);

    // Menangkap data lemparan dari HomePage secara aman lewat arguments bawaan route
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, String>? ??
        {
          'nama': '-',
          'layanan': '-',
          'tempat': '-',
          'tanggal': '-',
          'waktu': '-',
          'harga': '-',
          'barber': '-',
        };

    return Scaffold(
      backgroundColor: const Color(0xff0D0D0D),
      body: Stack(
        children: [
          // Background Aksesoris Confetti
          Positioned.fill(
            child: Opacity(
              opacity: 0.15,
              child: Image.asset(
                "assets/images/confetti.png",
                fit: BoxFit.cover,
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xff111111),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Lingkaran Icon Centang Sukses
                      Container(
                        width: 75,
                        height: 75,
                        decoration: const BoxDecoration(
                          color: primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Judul Sukses Klasik
                      Text(
                        "BOOKING BERHASIL!",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cinzel(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Tunjukkan invoice ini saat datang ke Barber",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 28), 

                      // Box Detail Invoice Mengikuti Desain Kotak Figma Baru Lu
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white24),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            _buildInvoiceRow(
                              Icons.person,
                              "Nama",
                              args['nama']!,
                            ),
                            _buildInvoiceRow(
                              Icons.content_cut,
                              "Layanan",
                              args['layanan']!,
                            ),
                            _buildInvoiceRow(
                              Icons.home,
                              "Tempat",
                              args['tempat']!,
                            ),
                            _buildInvoiceRow(
                              Icons.calendar_month,
                              "Tanggal",
                              args['tanggal']!,
                            ),
                            _buildInvoiceRow(
                              Icons.access_time,
                              "Waktu",
                              args['waktu']!,
                            ),
                            _buildInvoiceRow(
                              Icons.monetization_on,
                              "Harga",
                              args['harga']!,
                            ),
                            _buildInvoiceRow(
                              Icons.person_pin,
                              "Barber",
                              args['barber']!,
                              isLast: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Tombol Kembali ke Beranda
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              "/home",
                              (route) => false,
                            );
                          },
                          child: Text(
                            "KEMBALI KE BERANDA",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceRow(
    IconData icon,
    String title,
    String value, {
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xff2DB7F5), size: 18),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
