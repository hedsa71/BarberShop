import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  static const Color primary = Color(0xff2DB7F5);
  static const Color _bg = Color(0xff0D0D0D);
  final supabase = Supabase.instance.client;

  static const List<String> _bulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _filters = [
    'Semua',
    'Menunggu',
    'Diproses',
    'Selesai',
    'Dibatalkan',
  ];

  late Future<List<dynamic>> historiesFuture;
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    historiesFuture = getHistories();
  }

  Future<List<dynamic>> getHistories() async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final data = await supabase
        .from('bookings')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return data;
  }

  Future<void> _refresh() async {
    setState(() => historiesFuture = getHistories());
    await historiesFuture;
  }

  Future<void> cancelBooking(dynamic bookingId) async {
    try {
      await supabase
          .from('bookings')
          .update({'status': 'Dibatalkan'})
          .eq('id', bookingId);

      setState(() => historiesFuture = getHistories());
      if (!mounted) return;
      _toast("Booking berhasil dibatalkan");
    } catch (e) {
      if (!mounted) return;
      _toast("Gagal membatalkan booking: $e", error: true);
    }
  }

  void _toast(String msg, {bool error = false}) {
    final color = error ? Colors.redAccent : primary;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xff1b1b1b),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: color.withOpacity(0.5)),
          ),
          content: Row(
            children: [
              Icon(
                error ? Icons.error_outline : Icons.check_circle_outline,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  msg,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  String formatTanggal(dynamic tanggal) {
    if (tanggal == null) return "-";
    final d = DateTime.tryParse(tanggal.toString());
    if (d == null) return tanggal.toString();
    return "${d.day.toString().padLeft(2, '0')} ${_bulan[d.month - 1]} ${d.year}";
  }

  String formatJam(dynamic jam) {
    if (jam == null) return "-";
    final s = jam.toString();
    return RegExp(r'^\d{1,2}:\d{2}$').hasMatch(s)
        ? s.replaceFirst(':', '.')
        : s;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Selesai':
        return Colors.greenAccent;
      case 'Dibatalkan':
        return Colors.redAccent;
      case 'Diproses':
        return Colors.orangeAccent;
      default:
        return primary;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Selesai':
        return Icons.check_circle_rounded;
      case 'Dibatalkan':
        return Icons.cancel_rounded;
      case 'Diproses':
        return Icons.autorenew_rounded;
      default:
        return Icons.hourglass_top_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          "Riwayat Booking",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: historiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          if (snapshot.hasError) {
            return _emptyState(
              icon: Icons.wifi_off_rounded,
              title: "Gagal memuat riwayat",
              subtitle: "Periksa koneksi internet lalu coba lagi.",
              action: TextButton.icon(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded, color: primary),
                label: Text(
                  "Coba lagi",
                  style: GoogleFonts.poppins(color: primary),
                ),
              ),
            );
          }

          final all = snapshot.data ?? [];

          if (all.isEmpty) {
            return _emptyState(
              icon: Icons.event_note_rounded,
              title: "Belum ada riwayat booking",
              subtitle: "Booking pertamamu akan muncul di sini.",
            );
          }

          final histories = _filter == 'Semua'
              ? all
              : all
                    .where((e) => (e['status'] ?? 'Menunggu') == _filter)
                    .toList();

          return Column(
            children: [
              _filterBar(all),
              Expanded(
                child: RefreshIndicator(
                  color: primary,
                  backgroundColor: const Color(0xff171717),
                  onRefresh: _refresh,
                  child: histories.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: 300,
                              child: _emptyState(
                                icon: Icons.search_off_rounded,
                                title: "Tidak ada booking '$_filter'",
                                subtitle: "Coba pilih filter lain.",
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
                          itemCount: histories.length,
                          itemBuilder: (_, i) => Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 640),
                              child: _bookingCard(histories[i]),
                            ),
                          ),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _filterBar(List<dynamic> all) {
    int count(String f) => f == 'Semua'
        ? all.length
        : all.where((e) => (e['status'] ?? 'Menunggu') == f).length;

    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final f = _filters[i];
          final selected = f == _filter;
          return GestureDetector(
            onTap: () => setState(() => _filter = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? primary : const Color(0xff171717),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected ? primary : Colors.white12),
              ),
              child: Text(
                "$f (${count(f)})",
                style: GoogleFonts.poppins(
                  color: selected ? Colors.white : Colors.white70,
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withOpacity(0.1),
                border: Border.all(color: primary.withOpacity(0.35)),
              ),
              child: Icon(icon, color: primary, size: 34),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
            ),
            if (action != null) ...[const SizedBox(height: 8), action],
          ],
        ),
      ),
    );
  }

  Widget _bookingCard(dynamic item) {
    final status = (item["status"] ?? "Menunggu").toString();
    final color = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.content_cut,
                            color: primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item["layanan"]?.toString() ?? "-",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        statusBadge(status),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xff131313),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Column(
                        children: [
                          infoRow(
                            Icons.calendar_month,
                            "Tanggal",
                            formatTanggal(item["tanggal"]),
                          ),
                          infoRow(
                            Icons.access_time,
                            "Jam",
                            formatJam(item["jam"]),
                          ),
                          infoRow(
                            Icons.person_pin,
                            "Tukang Cukur",
                            item["tukang_cukur"]?.toString() ?? "-",
                          ),
                          infoRow(
                            Icons.home_rounded,
                            "Tempat",
                            item["tempat"]?.toString() ?? "-",
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                    if (status == "Menunggu") ...[
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: OutlinedButton.icon(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: Colors.redAccent,
                          ),
                          label: Text(
                            "Batalkan Booking",
                            style: GoogleFonts.poppins(
                              color: Colors.redAccent,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: Colors.redAccent.withOpacity(0.6),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _confirmCancel(item["id"]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(dynamic id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xff171717),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.white12),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.redAccent,
              size: 22,
            ),
            const SizedBox(width: 10),
            Text(
              "Batalkan Booking",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          "Yakin ingin membatalkan booking ini? Slot waktunya akan dibuka kembali untuk orang lain.",
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 12.5,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              "Tidak",
              style: GoogleFonts.poppins(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              "Ya, batalkan",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) await cancelBooking(id);
  }

  Widget statusBadge(String status) {
    final c = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_statusIcon(status), size: 12, color: c),
          const SizedBox(width: 5),
          Text(
            status,
            style: GoogleFonts.poppins(
              color: c,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget infoRow(
    IconData icon,
    String title,
    String value, {
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 16),
          const SizedBox(width: 10),
          Text(
            title,
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
