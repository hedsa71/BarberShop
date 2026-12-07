import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_widgets.dart';

class AdminBookingPage extends StatefulWidget {
  const AdminBookingPage({super.key});

  @override
  State<AdminBookingPage> createState() => _AdminBookingPageState();
}

class _AdminBookingPageState extends State<AdminBookingPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  late Future<List<dynamic>> _bookingsFuture;

  @override
  void initState() {
    super.initState();
    _bookingsFuture = getBookings();
  }

  Future<List<dynamic>> getBookings() async {
    final res = await supabase
        .from('bookings')
        .select()
        .order('created_at', ascending: false);

    return List<dynamic>.from(res);
  }

  void refresh() {
    setState(() {
      _bookingsFuture = getBookings();
    });
  }

  Future<void> updateBookingStatus(String id, String status) async {
    try {
      await supabase.from('bookings').update({'status': status}).eq('id', id);

      refresh();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Status booking berhasil diperbarui")),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal : $e")));
    }
  }

  Color statusColor(String status) => AdminUi.statusColor(status);

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: GoogleFonts.poppins(fontSize: 13))),
      ],
    );
  }

  Widget _bookingCard(Map booking) {
    final status = booking['status']?.toString() ?? "";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: AdminUi.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking['nama_pelanggan'] ?? '-',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              AdminStatusChip(
                label: status.isEmpty ? "-" : status,
                color: statusColor(status),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _infoRow(Icons.content_cut, booking['layanan']?.toString() ?? "-"),
          const SizedBox(height: 8),
          _infoRow(Icons.calendar_month, booking['tanggal']?.toString() ?? "-"),
          const SizedBox(height: 8),
          _infoRow(Icons.access_time, booking['jam']?.toString() ?? "-"),
          const SizedBox(height: 18),
          DropdownButtonFormField<String>(
            initialValue: booking['status']?.toString() ?? "Menunggu",
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: "Ubah Status",
              isDense: true,
            ),
            items: const [
              DropdownMenuItem(value: "Menunggu", child: Text("Menunggu")),
              DropdownMenuItem(value: "Diproses", child: Text("Diproses")),
              DropdownMenuItem(value: "Selesai", child: Text("Selesai")),
              DropdownMenuItem(value: "Dibatalkan", child: Text("Dibatalkan")),
            ],
            onChanged: (value) async {
              if (value == null) return;

              await updateBookingStatus(booking['id'].toString(), value);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _bookingsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        }

        final bookings = List<dynamic>.from(snapshot.data ?? []);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AdminPageHeader(title: "Data Booking"),
            Expanded(
              child: bookings.isEmpty
                  ? const AdminEmptyState("Belum ada booking")
                  : ListView.builder(
                      itemCount: bookings.length,
                      itemBuilder: (context, index) =>
                          _bookingCard(bookings[index]),
                    ),
            ),
          ],
        );
      },
    );
  }
}
