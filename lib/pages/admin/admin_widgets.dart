import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Warna & style bersama untuk semua halaman admin.
class AdminUi {
  static const Color primary = Color(0xff2DB7F5);
  static const Color dark = Color(0xff303030);

  static BoxDecoration cardDecoration({double radius = 16}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static Color statusColor(String status) {
    switch (status) {
      case "Diproses":
        return Colors.orange;
      case "Selesai":
        return Colors.green;
      case "Dibatalkan":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

/// Judul halaman + tombol aksi (opsional) di kanan.
class AdminPageHeader extends StatelessWidget {
  final String title;
  final Widget? action;

  const AdminPageHeader({super.key, required this.title, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

class AdminEmptyState extends StatelessWidget {
  final String message;

  const AdminEmptyState(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54),
      ),
    );
  }
}

/// Label status berbentuk pil.
class AdminStatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const AdminStatusChip({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class AdminIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double radius;

  const AdminIconBadge({
    super.key,
    required this.icon,
    this.color = Colors.blue,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withOpacity(.12),
      child: Icon(icon, color: color, size: radius),
    );
  }
}

/// Dialog konfirmasi hapus yang seragam.
Future<bool> showConfirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus"),
          ),
        ],
      );
    },
  );

  return result == true;
}
