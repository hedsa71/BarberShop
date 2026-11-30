import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TentangPage extends StatelessWidget {
  const TentangPage({super.key});

  static const Color primaryBlue = Color(0xff2DB7F5);
  static const Color _bg = Color(0xff0D0D0D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _topBar(context),
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _hero(),
                        const SizedBox(height: 22),
                        _stats(),
                        const SizedBox(height: 28),
                        _sectionTitle("Perjalanan Kami"),
                        _timelineItem(
                          "2016",
                          "Awal Mula",
                          "HAYVANBARBER.ID dibentuk dengan nama sebelumnya Hayvan Barberhouse, dengan ujung tombak pasar home service atau potong di teras rumah.",
                        ),
                        _timelineItem(
                          "2019",
                          "Punya Toko Sendiri",
                          "Karena banyaknya demand dari orang-orang terdekat dan dengan perbekalan yang cukup, berganti nama menjadi HAYVANBARBER.ID dengan satu toko di Jl. Raya Citayam, Kp. Pintu Air RT 004/009, sehingga segmen pasar meluas dan punya banyak customer baru.",
                        ),
                        _timelineItem(
                          "Kini",
                          "Capster Profesional",
                          "Saat ini ada 2 capster profesional, Ivan dan Otten, yang siap menampung keinginan customer dan merealisasikannya. Selain haircut, tersedia juga haircut delivery dan curly perm.",
                          isLast: true,
                        ),
                        const SizedBox(height: 22),
                        _sectionTitle("Harapan Kami"),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: primaryBlue.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: primaryBlue.withOpacity(0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.format_quote_rounded,
                                  color: primaryBlue,
                                  size: 28,
                                ),
                                Text(
                                  "Ke depannya kami ingin selalu memberi service terbaik dengan konsep \"customer is a friend\", sehingga tidak ada lagi tembok antara customer dan capster. Customer bebas dan mudah berkonsultasi untuk kebutuhannya.",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    height: 1.7,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        _footer(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xff111111),
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Icon(Icons.content_cut, color: primaryBlue, size: 22),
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
                  height: 1.1,
                ),
              ),
              Text(
                "BARBER.ID",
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
    );
  }

  Widget _hero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [primaryBlue.withOpacity(0.16), Colors.transparent],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "KENALAN DULU",
            style: GoogleFonts.poppins(
              color: primaryBlue,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "TENTANG KAMI",
            style: GoogleFonts.bebasNeue(
              color: Colors.white,
              fontSize: 46,
              letterSpacing: 1.5,
              height: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "\"HAYVAN BARBER\"",
            style: GoogleFonts.poppins(
              color: Colors.white60,
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stats() {
    Widget stat(String big, String small) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xff131313),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          children: [
            Text(
              big,
              style: GoogleFonts.poppins(
                color: primaryBlue,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              small,
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 10.5),
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          stat("2016", "Berdiri"),
          const SizedBox(width: 10),
          stat("2019", "Punya Toko"),
          const SizedBox(width: 10),
          stat("2", "Capster"),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: primaryBlue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            t,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _timelineItem(
    String tahun,
    String judul,
    String isi, {
    bool isLast = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 48,
              child: Column(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryBlue,
                      boxShadow: [
                        BoxShadow(
                          color: primaryBlue.withOpacity(0.5),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 1.5,
                        color: primaryBlue.withOpacity(0.3),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tahun,
                      style: GoogleFonts.poppins(
                        color: primaryBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      judul,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isi,
                      style: GoogleFonts.poppins(
                        color: Colors.white60,
                        fontSize: 12.5,
                        height: 1.65,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _footer() {
    return Container(
      width: double.infinity,
      color: const Color(0xff111111),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Wrap(
        spacing: 28,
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
          _footerItem(Icons.call_outlined, "HUBUNGI KAMI", "08xx-xxxx-xxxx"),
          _footerItem(Icons.tag, "FOLLOW US", "hayvanbarber.id"),
        ],
      ),
    );
  }

  Widget _footerItem(IconData icon, String title, String value) {
    return SizedBox(
      width: 220,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryBlue, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    color: Colors.white54,
                    fontSize: 11,
                    height: 1.5,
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
