import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TentangPage extends StatelessWidget {
  const TentangPage({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xff2DB7F5);

    return Scaffold(
      backgroundColor: const Color(0xff0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // NAVBAR
              Container(
                width: double.infinity,
                color: const Color(0xff111111),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.content_cut, color: primaryBlue, size: 24),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "HAYVAN",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              "BARBER",
                              style: GoogleFonts.poppins(
                                color: Colors.white54,
                                fontSize: 9,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text(
                            "BERANDA",
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Text(
                          "TENTANG",
                          style: GoogleFonts.poppins(
                            color: primaryBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Text(
                          "SETTING",
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // JUDUL
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                child: Text(
                  "TENTANG KAMI",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  '"HAYVAN BARBER"',
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  "HAYVANBARBER.ID di bentuk sejak tahun 2016 dengan nama "
                  "sebelumnya hayvan barberhouse dengan mengujung tombak "
                  "market pasar home service atau potong di teras rumah. "
                  "Seiring waktu karena banyaknya demand dari orang orang "
                  "terdekat dan dengan perbekalan yang cukup hayvanbarber "
                  "house berganti nama menjadi HAYVANBARBER.ID di tahun 2019 "
                  "dengan menyediakan satu tempat toko yang berlokasi di Jl. "
                  "Raya citayam Kp pintu air rt 004/009 sehingga segmen "
                  "pasar meluas dan mempunyai banyak customer baru. Saat ini "
                  "sudah ada 2 capster yang profesional bernama ivan dan "
                  "otten yang siap menampung keinginan customer dan "
                  "merealisasikannya. Hayvanbarber.id tidak hanya "
                  "menyediakan haircut ada juga haircut delivery, curly "
                  "perm Harapan kami untuk kedepannya agar selalu memberi "
                  "service terbaik dengan konsep customer is a friend. "
                  "sehingga tidak ada lagi tembok antara customer dan "
                  "capster dengan tujuan si customer bebas dan dengan "
                  "mudah bisa konsultasi untuk kebutuhan",
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // FOOTER
              Container(
                width: double.infinity,
                color: const Color(0xff111111),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Wrap(
                  spacing: 32,
                  runSpacing: 20,
                  children: [
                    _footerItem(
                      Icons.location_on_outlined,
                      "LOKASI",
                      "Pabuaran, Kec. Bojong Gede,\nBogor, Jawa Barat 16921",
                    ),
                    _footerItem(
                      Icons.access_time,
                      "JAM BUKA",
                      "10.00 – 21.00 WIB\nBuka Setiap Hari",
                    ),
                    _footerItem(
                      Icons.call_outlined,
                      "HUBUNGI KAMI",
                      "08xx-xxxx-xxxx",
                    ),
                    _footerItem(
                      Icons.tag,
                      "FOLLOW US",
                      "hayvanbarber.id",
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _footerItem(IconData icon, String title, String value) {
    return SizedBox(
      width: 190,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white54, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    color: Colors.white54,
                    fontSize: 10,
                    height: 1.4,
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