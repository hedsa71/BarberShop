import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LayananSection extends StatelessWidget {
  final List<Map<String, dynamic>> layananList;
  final bool isLoading;
  final String? selectedService;
  final ValueChanged<String?> onSelected;

  const LayananSection({
    super.key,
    required this.layananList,
    required this.isLoading,
    required this.selectedService,
    required this.onSelected,
  });

  IconData _iconForLayanan(String nama) {
    final lower = nama.toLowerCase();
    if (lower.contains('color') || lower.contains('warna')) {
      return Icons.brush;
    }
    return Icons.content_cut;
  }

  String _formatHarga(dynamic harga) {
    final n = int.tryParse(harga.toString()) ?? 0;
    final digits = n.toString();
    final formatted = digits.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return 'Rp. $formatted';
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xff2DB7F5);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 3, height: 16, color: primaryBlue),
              const SizedBox(width: 8),
              Text(
                "PILIH LAYANAN",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Text(
            "Pilih layanan barber, tanggal dan waktu yang tersedia",
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
          ),
          const SizedBox(height: 16),

          if (isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: CircularProgressIndicator(color: primaryBlue),
              ),
            )
          else if (layananList.isEmpty)
            Text(
              "Belum ada layanan tersedia",
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
            )
          else
            SizedBox(
              height: 148,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: layananList.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = layananList[index];
                  final title = item['nama_layanan']?.toString() ?? '-';
                  final harga = _formatHarga(item['harga']);
                  final durasiValue = item['durasi'];
                  final duration = durasiValue == null
                      ? '-'
                      : '$durasiValue Menit';
                  final icon = _iconForLayanan(title);

                  return SizedBox(
                    width: 130,
                    child: _buildServiceCard(
                      title,
                      duration,
                      harga,
                      icon,
                      selectedService == title ? primaryBlue : Colors.white12,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(
    String title,
    String duration,
    String price,
    IconData icon,
    Color borderColor,
  ) {
    return GestureDetector(
      onTap: () => onSelected(title),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xff131313),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xff2DB7F5), size: 28),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              duration,
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 10),
            ),
            const SizedBox(height: 12),
            Text(
              price,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
