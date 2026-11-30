import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BookingSection extends StatelessWidget {
  final TextEditingController nameController;
  final List<String> serviceItems;
  final List<Map<String, dynamic>> tukangCukurList;
  final String? selectedService;
  final String? selectedBranch;
  final String? selectedBarber;
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;

  final ValueChanged<String?> onServiceChanged;
  final ValueChanged<String?> onBranchChanged;
  final ValueChanged<String?> onBarberChanged;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final VoidCallback onBookingPressed;

  const BookingSection({
    super.key,
    required this.nameController,
    required this.serviceItems,
    required this.tukangCukurList,
    required this.selectedService,
    required this.selectedBranch,
    required this.selectedBarber,
    required this.selectedDate,
    required this.selectedTime,
    required this.onServiceChanged,
    required this.onBranchChanged,
    required this.onBarberChanged,
    required this.onPickDate,
    required this.onPickTime,
    required this.onBookingPressed,
  });

  static const Color _blue = Color(0xff2DB7F5);
  static const Color _card = Color(0xff131313);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul section
              Text(
                "Booking Sekarang",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Isi data di bawah, kami siapkan kursinya.",
                style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 20),

              // 1. Data & layanan
              _stepHeader(1, "Data & Layanan"),
              _inputField(
                controller: nameController,
                hintText: "Masukkan nama anda",
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 12),
              _dropdown(
                value: selectedService,
                hint: "Pilih Layanan",
                icon: Icons.content_cut,
                items: serviceItems,
                onChanged: onServiceChanged,
              ),
              const SizedBox(height: 12),
              _dropdown(
                value: selectedBranch,
                hint: "Pilih Tempat",
                icon: Icons.home_outlined,
                items: const ["On The Spot", "Home Service"],
                onChanged: onBranchChanged,
              ),

              const SizedBox(height: 24),

              // 2. Tukang cukur
              _stepHeader(2, "Tukang Cukur"),
              _dropdown(
                value: selectedBarber,
                hint: "Pilih Tukang Cukur",
                icon: Icons.person_pin_outlined,
                items: tukangCukurList
                    .map((e) => e['nama_tukang_cukur'].toString())
                    .toList(),
                onChanged: onBarberChanged,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _showTukangCukurList(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                  ),
                  icon: const Icon(
                    Icons.groups_outlined,
                    size: 16,
                    color: _blue,
                  ),
                  label: Text(
                    "Lihat Semua Tukang Cukur",
                    style: GoogleFonts.poppins(
                      color: _blue,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (selectedBarber != null) _selectedBarberCard(),

              const SizedBox(height: 18),

              // 3. Jadwal
              _stepHeader(3, "Jadwal"),
              Row(
                children: [
                  Expanded(
                    child: _clickableField(
                      text: selectedDate == null
                          ? "Pilih Tanggal"
                          : _fmtTanggal(selectedDate!),
                      icon: Icons.calendar_today_outlined,
                      filled: selectedDate != null,
                      onTap: onPickDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _clickableField(
                      text: selectedTime == null
                          ? "Pilih Waktu"
                          : _fmtWaktu(selectedTime!),
                      icon: Icons.access_time,
                      filled: selectedTime != null,
                      onTap: onPickTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Colors.white30,
                    size: 13,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      "Pilih layanan, tukang cukur, dan tanggal dulu agar slot waktu muncul.",
                      style: GoogleFonts.poppins(
                        color: Colors.white38,
                        fontSize: 10.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // Tombol utama
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: _blue.withOpacity(0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _blue,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onBookingPressed,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.event_available_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "PESAN SEKARANG",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  // ---------------------------------------------------------------
  // Bottom sheet daftar tukang cukur (sudah anti-overflow)
  // ---------------------------------------------------------------
  void _showTukangCukurList(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xff111111),
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                child: Text(
                  "Daftar Tukang Cukur",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Text(
                  "Ketuk salah satu untuk memilih.",
                  style: GoogleFonts.poppins(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ),
              if (tukangCukurList.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: Text(
                    "Belum ada data tukang cukur",
                    style: GoogleFonts.poppins(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: tukangCukurList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final item = tukangCukurList[index];
                      final nama = item['nama_tukang_cukur']?.toString() ?? '-';
                      final keahlian =
                          item['deskripsi_keahlian']?.toString() ?? '-';
                      final dipilih = nama == selectedBarber;

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          onBarberChanged(nama);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: dipilih ? _blue.withOpacity(0.10) : _card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: dipilih
                                  ? _blue.withOpacity(0.7)
                                  : Colors.white12,
                            ),
                          ),
                          child: Row(
                            children: [
                              _avatar(nama, 22),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      nama,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      keahlian,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white54,
                                        fontSize: 12,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (dipilih)
                                const Padding(
                                  padding: EdgeInsets.only(left: 8),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: _blue,
                                    size: 22,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------
  // Komponen kecil
  // ---------------------------------------------------------------
  Widget _stepHeader(int n, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _blue.withOpacity(0.15),
              border: Border.all(color: _blue.withOpacity(0.6)),
            ),
            child: Text(
              "$n",
              style: GoogleFonts.poppins(
                color: _blue,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title.toUpperCase(),
            style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Divider(color: Colors.white12, height: 1)),
        ],
      ),
    );
  }

  Widget _avatar(String nama, double radius) {
    final inisial = nama.trim().isEmpty ? '?' : nama.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: _blue,
      child: Text(
        inisial,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }

  Widget _selectedBarberCard() {
    final match = tukangCukurList.firstWhere(
      (e) => e['nama_tukang_cukur']?.toString() == selectedBarber,
      orElse: () => {},
    );
    final keahlian = match['deskripsi_keahlian']?.toString() ?? '';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _blue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _blue.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          _avatar(selectedBarber ?? '', 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedBarber ?? '',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                if (keahlian.isNotEmpty)
                  Text(
                    keahlian,
                    style: GoogleFonts.poppins(
                      color: Colors.white60,
                      fontSize: 11.5,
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

  BoxDecoration _fieldDecoration({bool active = false}) {
    return BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: active
            ? _blue.withOpacity(0.55)
            : Colors.white.withOpacity(0.12),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
      cursorColor: _blue,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.poppins(color: Colors.white38, fontSize: 13),
        prefixIcon: Icon(icon, color: _blue, size: 20),
        filled: true,
        fillColor: _card,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _blue),
        ),
      ),
    );
  }

  Widget _fieldRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, color: _blue, size: 20),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(color: color, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _dropdown({
    required String? value,
    required String hint,
    required IconData icon,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final safeValue = items.contains(value) ? value : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: _fieldDecoration(active: safeValue != null),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: safeValue,
          isExpanded: true,
          dropdownColor: const Color(0xff1a1a1a),
          borderRadius: BorderRadius.circular(14),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.white54,
          ),
          hint: _fieldRow(icon, hint, Colors.white54),
          selectedItemBuilder: (_) =>
              items.map((e) => _fieldRow(icon, e, Colors.white)).toList(),
          items: items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _clickableField({
    required String text,
    required IconData icon,
    required VoidCallback onTap,
    bool filled = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: _fieldDecoration(active: filled),
        child: _fieldRow(icon, text, filled ? Colors.white : Colors.white54),
      ),
    );
  }

  String _fmtTanggal(DateTime d) =>
      "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";

  String _fmtWaktu(TimeOfDay t) =>
      "${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}";
}
