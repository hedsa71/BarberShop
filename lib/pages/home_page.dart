import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Color primary = const Color(0xff2DB7F5);

  String? layanan;
  String? tempat;
  String? jam;
  String? tukangCukur;
  DateTime? selectedDate;

  final layananList = ["Hair Cut Dewasa", "Hair Cut Anak-Anak", "Hair Coloring", "Curly Perm", "Shaving"];
  final tempatList = ["On The Spot", "Home Service"];
  final jamList = ["10.00", "11.00", "13.00", "15.00", "17.00", "19.00"];
  final tukangCukurList = ["Dhanar", "Giovanno", "Opung"];

  String getHarga() {
    if (layanan == "Hair Cut Dewasa") return "Rp25.000";
    if (layanan == "Hair Cut Anak-Anak") return "Rp20.000";
    if (layanan == "Hair Coloring") return "Rp120.000";
    if (layanan == "Curly Perm") return "Rp175.000";
    if (layanan == "Shaving") return "Rp20.000";
    return "Rp0";
  }

  void clearForm() {
    setState(() {
      layanan = null;
      tempat = null;
      jam = null;
      tukangCukur = null;
      selectedDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              header(),

              banner(),

              const SizedBox(height: 24),

              sectionTitle(
                "PILIH LAYANAN",
                "Pilih layanan barber yang sesuai dengan keinginan",
              ),

              const SizedBox(height: 18),

              SizedBox(
                height: 210,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  children: [
                    serviceCard(
                      Icons.content_cut,
                      "Hair Cut",
                      "30 Menit",
                      "Dewasa Rp25K\nAnak Rp20K",
                    ),
                    serviceCard(
                      Icons.brush,
                      "Hair Coloring",
                      "180 Menit",
                      "Rp120.000",
                    ),
                    serviceCard(
                      Icons.face,
                      "Curly Perm",
                      "120 Menit",
                      "Rp175.000",
                    ),
                    serviceCard(
                      Icons.face_retouching_natural,
                      "Shaving",
                      "20 Menit",
                      "Rp20.000",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              bookingBox(),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.content_cut, color: primary, size: 24),
          ),

          const SizedBox(width: 12),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "HAYVAN",
                style: GoogleFonts.bebasNeue(
                  color: Colors.white,
                  fontSize: 28,
                  letterSpacing: 1,
                ),
              ),
              Text(
                "BARBER.ID",
                style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),

          const Spacer(),

          iconButton(Icons.history, "/history"),

          const SizedBox(width: 8),

          iconButton(Icons.person_outline, "/profile"),

          const SizedBox(width: 8),

          iconButton(Icons.settings, "/settings"),
        ],
      ),
    );
  }

  Widget iconButton(IconData icon, String route) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: () {
          Navigator.pushNamed(context, route);
        },
        icon: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget banner() {
    return Container(
      height: 230,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        image: const DecorationImage(
          image: AssetImage("assets/images/barber_dashboard.jpg"),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Colors.black.withOpacity(0.45),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Text(
              "LOOK GOOD, FEEL GOOD",
              style: GoogleFonts.poppins(
                color: primary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "CLASSIC CUTS\nMODERN STYLE",
              style: GoogleFonts.bebasNeue(
                color: Colors.white,
                fontSize: 38,
                height: 1,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Booking potongan rambut favoritmu sekarang.",
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.bebasNeue(
                color: Colors.white,
                fontSize: 30,
                letterSpacing: 1,
              ),
            ),
            Text(
              subtitle,
              style: GoogleFonts.poppins(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget serviceCard(IconData icon, String title, String time, String price) {
    return Container(
      width: 145,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xff1A1A1A),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: primary, size: 46),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            time,
            style: GoogleFonts.poppins(color: Colors.white60, fontSize: 11),
          ),
          const Spacer(),
          Text(
            price,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget bookingBox() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_month, color: primary),
              const SizedBox(width: 8),
              Text(
                "BOOKING",
                style: GoogleFonts.bebasNeue(
                  color: primary,
                  fontSize: 26,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          dropdownBox(
            title: "Pilih Layanan",
            value: layanan,
            items: layananList,
            icon: Icons.content_cut,
            onChanged: (value) {
              setState(() => layanan = value);
            },
          ),

          const SizedBox(height: 10),

          dropdownBox(
            title: "Pilih Tempat",
            value: tempat,
            items: tempatList,
            icon: Icons.home,
            onChanged: (value) {
              setState(() => tempat = value);
            },
          ),

          const SizedBox(height: 10),

          dateBox(),

          const SizedBox(height: 10),

          dropdownBox(
            title: "Pilih Waktu",
            value: jam,
            items: jamList,
            icon: Icons.access_time,
            onChanged: (value) {
              setState(() => jam = value);
            },
          ),

          const SizedBox(height: 10),

          dropdownBox(
            title: "Pilih Tukang Cukur",
            value: tukangCukur,
            items: tukangCukurList,
            icon: Icons.person_pin,
            onChanged: (value) {
              setState(() => tukangCukur = value);
            },
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                if (layanan == null ||
                    tempat == null ||
                    selectedDate == null ||
                    jam == null ||
                    tukangCukur == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Lengkapi semua data booking"),
                    ),
                  );
                  return;
                }

                showConfirmDialog();
              },
              child: Text(
                "PESAN SEKARANG",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget dropdownBox({
    required String title,
    required String? value,
    required List<String> items,
    required IconData icon,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Row(
            children: [
              Icon(icon, color: primary, size: 20),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          dropdownColor: const Color(0xff171717),
          iconEnabledColor: Colors.white54,
          isExpanded: true,
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item,
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget dateBox() {
    return GestureDetector(
      onTap: () async {
        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime(2030),
        );

        if (picked != null) {
          setState(() => selectedDate = picked);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_month, color: primary, size: 20),
            const SizedBox(width: 12),
            Text(
              selectedDate == null
                  ? "Pilih Tanggal"
                  : DateFormat('dd MMMM yyyy').format(selectedDate!),
              style: GoogleFonts.poppins(
                color: selectedDate == null ? Colors.white70 : Colors.white,
                fontSize: 13,
              ),
            ),
            const Spacer(),
            const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  void showConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xff171717),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: primary,
                  child: const Icon(
                    Icons.calendar_month,
                    color: Colors.white,
                    size: 34,
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  "KONFIRMASI BOOKING",
                  style: GoogleFonts.bebasNeue(
                    color: Colors.white,
                    fontSize: 30,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  "Konfirmasi dan cek kembali pesanan anda",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white24),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      confirmItem(Icons.content_cut, "Layanan", layanan!),
                      confirmItem(Icons.home, "Tempat", tempat!),
                      confirmItem(
                        Icons.calendar_month,
                        "Tanggal",
                        DateFormat('dd MMMM yyyy').format(selectedDate!),
                      ),
                      confirmItem(Icons.access_time, "Waktu", jam!),
                      confirmItem(Icons.person, "Tukang Cukur", tukangCukur!),
                      confirmItem(
                        Icons.payments,
                        "Harga",
                        getHarga(),
                        last: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white24),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          "BATAL",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          showSuccessDialog();
                        },
                        child: Text(
                          "KONFIRMASI",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xff171717),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.green,
                  child: Icon(Icons.check, color: Colors.white, size: 35),
                ),

                const SizedBox(height: 18),

                Text(
                  "BOOKING BERHASIL",
                  style: GoogleFonts.bebasNeue(
                    color: Colors.white,
                    fontSize: 30,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Terima kasih telah melakukan booking.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(color: Colors.white60),
                ),
              ],
            ),
          ),
        );
      },
    );

    Future.delayed(const Duration(seconds: 1), () {
      Navigator.pop(context);

      clearForm();

      Navigator.pushNamed(context, "/booking-success");
    });
  }

  Widget confirmItem(
    IconData icon,
    String title,
    String value, {
    bool last = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
