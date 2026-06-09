import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BookingSuccessPage extends StatelessWidget {
  const BookingSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xff2DB7F5);

    return Scaffold(
      backgroundColor: const Color(0xff0D0D0D),

      body: Stack(
        children: [
          // PARTICLE BACKGROUND
          Positioned.fill(
            child: Opacity(
              opacity: 0.25,
              child: Image.asset(
                "assets/images/confetti.png",
                fit: BoxFit.cover,
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),

                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(26),

                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.72),
                    borderRadius: BorderRadius.circular(28),

                    border: Border.all(color: Colors.white12),
                  ),

                  child: Column(
                    children: [
                      // ICON
                      Container(
                        width: 120,
                        height: 120,

                        decoration: BoxDecoration(
                          shape: BoxShape.circle,

                          border: Border.all(color: primary, width: 2),

                          color: primary.withOpacity(0.08),
                        ),

                        child: const Icon(
                          Icons.check,
                          color: primary,
                          size: 70,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // TITLE
                      Text(
                        "BOOKING BERHASIL",
                        textAlign: TextAlign.center,

                        style: GoogleFonts.bebasNeue(
                          color: Colors.white,
                          fontSize: 42,
                          letterSpacing: 2,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "Terima kasih, booking anda telah kami terima",
                        textAlign: TextAlign.center,

                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // INVOICE BOX
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white24),

                          borderRadius: BorderRadius.circular(16),
                        ),

                        child: Column(
                          children: [
                            invoiceItem("Nama", "Gio"),

                            invoiceItem("Layanan", "Curly Perm"),

                            invoiceItem("Tempat", "On The Spot"),

                            invoiceItem("Tanggal", "20 Maret 2026"),

                            invoiceItem("Waktu", "13.00"),

                            invoiceItem("Total Harga", "Rp25.000", last: true),
                          ],
                        ),
                      ),

                      const SizedBox(height: 35),

                      // BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 58,

                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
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

  Widget invoiceItem(String title, String value, {bool last = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),

      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: Colors.white12)),
      ),

      child: Row(
        children: [
          Expanded(
            child: Text(
              title,

              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
            ),
          ),

          Text(
            value,

            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
