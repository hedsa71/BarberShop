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

  static const Color _blue = Color(0xff2DB7F5);

  IconData _iconForLayanan(String nama) {
    final lower = nama.toLowerCase();
    if (lower.contains('color') || lower.contains('warna')) {
      return Icons.brush_rounded;
    }
    if (lower.contains('perm') || lower.contains('curly')) {
      return Icons.waves_rounded;
    }
    if (lower.contains('anak') || lower.contains('kid')) {
      return Icons.child_care_rounded;
    }
    return Icons.content_cut;
  }

  String _formatHarga(dynamic harga) {
    final n = int.tryParse(harga.toString()) ?? 0;
    final formatted = n.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return 'Rp. $formatted';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                "Pilih Layanan",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            "Geser untuk melihat semua layanan, lalu ketuk untuk memilih.",
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11.5),
          ),
          const SizedBox(height: 16),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator(color: _blue)),
            )
          else if (layananList.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xff131313),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.inbox_outlined, color: Colors.white38),
                  const SizedBox(width: 12),
                  Text(
                    "Belum ada layanan tersedia",
                    style: GoogleFonts.poppins(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 176,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: layananList.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = layananList[index];
                  final title = item['nama_layanan']?.toString() ?? '-';
                  final durasi = item['durasi'];
                  return SizedBox(
                    width: 142,
                    child: _buildServiceCard(
                      title: title,
                      duration: durasi == null ? '-' : '$durasi Menit',
                      price: _formatHarga(item['harga']),
                      icon: _iconForLayanan(title),
                      selected: selectedService == title,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildServiceCard({
    required String title,
    required String duration,
    required String price,
    required IconData icon,
    required bool selected,
  }) {
    return GestureDetector(
      onTap: () => onSelected(title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_blue.withOpacity(0.18), const Color(0xff131313)],
                )
              : null,
          color: selected ? null : const Color(0xff131313),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? _blue : Colors.white12,
            width: selected ? 1.6 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: _blue.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: SizedBox(
                height: 0,
                child: selected
                    ? const OverflowBox(
                        maxHeight: 20,
                        alignment: Alignment.topRight,
                        child: Icon(
                          Icons.check_circle_rounded,
                          color: _blue,
                          size: 18,
                        ),
                      )
                    : null,
              ),
            ),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _blue.withOpacity(selected ? 0.25 : 0.12),
              ),
              child: Icon(icon, color: _blue, size: 22),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Center(
                child: Text(
                  title,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    height: 1.25,
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.timelapse_rounded,
                    size: 11,
                    color: Colors.white54,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    duration,
                    style: GoogleFonts.poppins(
                      color: Colors.white54,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              price,
              style: GoogleFonts.poppins(
                color: _blue,
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
