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

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xff2DB7F5);

    return Column(
      children: [
        // 3. FORM INPUT
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              _buildInputField(
                controller: nameController,
                hintText: "Masukkan nama anda",
                icon: Icons.person_outline,
                readOnly: false,
              ),
              const SizedBox(height: 12),

              _buildDropdownField(
                value: selectedService,
                hintText: "Pilih Layanan",
                icon: Icons.content_cut,
                items: serviceItems,
                onChanged: onServiceChanged,
              ),
              const SizedBox(height: 12),

              _buildDropdownField(
                value: selectedBranch,
                hintText: "Pilih Tempat",
                icon: Icons.home_outlined,
                items: ["On The Spot", "Home Service"],
                onChanged: onBranchChanged,
              ),
              const SizedBox(height: 12),

              _buildClickableField(
                text: selectedDate == null
                    ? "Pilih Tanggal"
                    : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                icon: Icons.calendar_today_outlined,
                onTap: onPickDate,
              ),
              const SizedBox(height: 12),

              _buildClickableField(
                text: selectedTime == null
                    ? "Pilih Waktu"
                    : selectedTime!.format(context),
                icon: Icons.access_time,
                onTap: onPickTime,
              ),
              const SizedBox(height: 12),

              _buildDropdownField(
                value: selectedBarber,
                hintText: "Pilih Tukang Cukur",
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
                      vertical: 4,
                    ),
                  ),
                  icon: const Icon(
                    Icons.groups_outlined,
                    size: 16,
                    color: Color(0xff2DB7F5),
                  ),
                  label: Text(
                    "Lihat Semua Tukang Cukur",
                    style: GoogleFonts.poppins(
                      color: const Color(0xff2DB7F5),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (selectedBarber != null) _buildKeahlianCaption(),
            ],
          ),
        ),

        const SizedBox(height: 30),

        // 4. BUTTON UTAMA
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: onBookingPressed,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.calendar_today,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "PESAN SEKARANG",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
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

  void _showTukangCukurList(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xff111111),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Daftar Tukang Cukur",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (tukangCukurList.isEmpty)
                Text(
                  "Belum ada data tukang cukur",
                  style: GoogleFonts.poppins(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(sheetContext).size.height * 0.5,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: tukangCukurList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = tukangCukurList[index];
                      final nama = item['nama_tukang_cukur']?.toString() ?? '-';
                      final keahlian =
                          item['deskripsi_keahlian']?.toString() ?? '-';

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xff131313),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CircleAvatar(
                              radius: 20,
                              backgroundColor: Color(0xff2DB7F5),
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nama,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    keahlian,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKeahlianCaption() {
    final match = tukangCukurList.firstWhere(
      (e) => e['nama_tukang_cukur']?.toString() == selectedBarber,
      orElse: () => {},
    );
    final keahlian = match['deskripsi_keahlian']?.toString();

    if (keahlian == null || keahlian.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 4, right: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Colors.white38, size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              keahlian,
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool readOnly = false,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: const Color(0xff2DB7F5), size: 20),
        filled: true,
        fillColor: const Color(0xff131313),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required String hintText,
    required IconData icon,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xff131313),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Row(
            children: [
              Icon(icon, color: const Color(0xff2DB7F5), size: 20),
              const SizedBox(width: 14),
              Text(
                hintText,
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          dropdownColor: const Color(0xff131313),
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
          isExpanded: true,
          items: items
              .map(
                (String item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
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

  Widget _buildClickableField({
    required String text,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xff131313),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xff2DB7F5), size: 20),
            const SizedBox(width: 14),
            Text(
              text,
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
