import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final Color primary = const Color(0xff2DB7F5);

  String? layanan;
  String? tukangCukur;
  String? jam;
  String? tempat;
  DateTime? selectedDate;

  final List<String> layananList = [
    "Hair Cut",
    "Hair Coloring",
    "Curly Perm",
    "Shaving",
  ];

  final List<String> tempatList = ["On The Spot", "Home Service"];

  final List<String> tukangCukurList = [
    "Dhanar",
    "Giovanno",
    "Opung",
  ];

  final List<String> jamList = [
    "10.00",
    "11.00",
    "13.00",
    "15.00",
    "17.00",
    "19.00",
  ];

  String getHarga() {
    if (layanan == "Hair Cut") return "Rp25.000";
    if (layanan == "Hair Coloring") return "Rp120.000";
    if (layanan == "Curly Perm") return "Rp175.000";
    if (layanan == "Shaving") return "Rp20.000";
    return "Rp0";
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
          "Booking Barber",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Buat Jadwal Cukur",
              style: GoogleFonts.bebasNeue(
                color: Colors.white,
                fontSize: 40,
                letterSpacing: 1,
              ),
            ),
            Text(
              "Pilih layanan, tempat, tanggal, waktu, dan barber.",
              style: GoogleFonts.poppins(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 28),

            dropdownBox(
              title: "Pilih Layanan",
              value: layanan,
              items: layananList,
              icon: Icons.content_cut,
              onChanged: (value) {
                setState(() {
                  layanan = value;
                });
              },
            ),

            const SizedBox(height: 18),

            dropdownBox(
              title: "Pilih Tempat",
              value: tempat,
              items: tempatList,
              icon: Icons.home,
              onChanged: (value) {
                setState(() {
                  tempat = value;
                });
              },
            ),

            const SizedBox(height: 18),

            dateBox(),

            const SizedBox(height: 18),

            dropdownBox(
              title: "Pilih Jam",
              value: jam,
              items: jamList,
              icon: Icons.access_time,
              onChanged: (value) {
                setState(() {
                  jam = value;
                });
              },
            ),

            const SizedBox(height: 18),

            dropdownBox(
              title: "Pilih Tukang Cukur",
              value: tukangCukur,
              items: tukangCukurList,
              icon: Icons.person_pin,
              onChanged: (value) {
                setState(() {
                  tukangCukur = value;
                });
              },
            ),

            const SizedBox(height: 32),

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
                  if (layanan == null ||
                      tempat == null ||
                      jam == null ||
                      tukangCukur == null ||
                      selectedDate == null) {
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
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Row(
            children: [
              Icon(icon, color: primary),
              const SizedBox(width: 12),
              Text(title, style: GoogleFonts.poppins(color: Colors.white60)),
            ],
          ),
          dropdownColor: const Color(0xff171717),
          iconEnabledColor: Colors.white,
          isExpanded: true,
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item,
                style: GoogleFonts.poppins(color: Colors.white),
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
          setState(() {
            selectedDate = picked;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        decoration: BoxDecoration(
          color: const Color(0xff171717),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_month, color: primary),
            const SizedBox(width: 12),
            Text(
              selectedDate == null
                  ? "Pilih Tanggal"
                  : DateFormat('dd MMMM yyyy').format(selectedDate!),
              style: GoogleFonts.poppins(
                color: selectedDate == null ? Colors.white60 : Colors.white,
                fontSize: 13,
              ),
            ),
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
                          Navigator.pushReplacementNamed(
                            context,
                            "/booking-success",
                          );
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
