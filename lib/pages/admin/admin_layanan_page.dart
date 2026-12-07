import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_widgets.dart';

class AdminLayananPage extends StatefulWidget {
  const AdminLayananPage({super.key});

  @override
  State<AdminLayananPage> createState() => _AdminLayananPageState();
}

class _AdminLayananPageState extends State<AdminLayananPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  late Future<List<dynamic>> _layananFuture;

  @override
  void initState() {
    super.initState();
    _layananFuture = getLayanan();
  }

  Future<List<dynamic>> getLayanan() async {
    final res = await supabase
        .from('layanan')
        .select()
        .order('created_at', ascending: false);

    return List<dynamic>.from(res);
  }

  void refresh() {
    setState(() {
      _layananFuture = getLayanan();
    });
  }

  void _snack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> deleteLayanan(String id) async {
    await supabase.from('layanan').delete().eq('id', id);

    refresh();

    if (!mounted) return;

    _snack("Layanan berhasil dihapus");
  }

  /// Dialog form yang dipakai bersama oleh tambah & edit.
  Future<void> _showForm({
    required String title,
    required String submitLabel,
    required TextEditingController namaController,
    required TextEditingController hargaController,
    required TextEditingController durasiController,
    required Future<void> Function() onSubmit,
    required String successMessage,
  }) async {
    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: "Nama Layanan"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hargaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Harga"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: durasiController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Durasi (menit)",
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () async {
                await onSubmit();

                if (mounted) {
                  Navigator.pop(context);
                }

                refresh();

                if (!mounted) return;

                _snack(successMessage);
              },
              child: Text(submitLabel),
            ),
          ],
        );
      },
    );
  }

  Future<void> editLayanan(
    String id,
    String nama,
    String harga,
    String durasi,
  ) async {
    final namaController = TextEditingController(text: nama);
    final hargaController = TextEditingController(text: harga);
    final durasiController = TextEditingController(text: durasi);

    await _showForm(
      title: "Edit Layanan",
      submitLabel: "Simpan",
      namaController: namaController,
      hargaController: hargaController,
      durasiController: durasiController,
      successMessage: "Layanan berhasil diperbarui",
      onSubmit: () async {
        await supabase
            .from('layanan')
            .update({
              'nama_layanan': namaController.text,
              'harga': int.parse(hargaController.text),
              'durasi': int.parse(durasiController.text),
            })
            .eq('id', id);
      },
    );
  }

  Future<void> tambahLayanan() async {
    final namaController = TextEditingController();
    final hargaController = TextEditingController();
    final durasiController = TextEditingController();

    await _showForm(
      title: "Tambah Layanan",
      submitLabel: "Tambah",
      namaController: namaController,
      hargaController: hargaController,
      durasiController: durasiController,
      successMessage: "Layanan berhasil ditambahkan",
      onSubmit: () async {
        await supabase.from('layanan').insert({
          'nama_layanan': namaController.text,
          'harga': int.parse(hargaController.text),
          'durasi': int.parse(durasiController.text),
        });
      },
    );
  }

  Widget _layananCard(Map l) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: AdminUi.cardDecoration(),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: const AdminIconBadge(icon: Icons.content_cut),
        title: Text(
          l['nama_layanan']?.toString() ?? "-",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            "Rp ${l['harga']} • ${l['durasi'] ?? '-'} Menit",
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: "Edit",
              onPressed: () {
                editLayanan(
                  l['id'].toString(),
                  l['nama_layanan'].toString(),
                  l['harga'].toString(),
                  (l['durasi'] ?? '').toString(),
                );
              },
              icon: const Icon(Icons.edit, color: Colors.blue),
            ),
            IconButton(
              tooltip: "Hapus",
              onPressed: () async {
                final delete = await showConfirmDelete(
                  context,
                  title: "Hapus Layanan",
                  message: "Yakin ingin menghapus layanan ini?",
                );

                if (delete) {
                  await deleteLayanan(l['id'].toString());
                }
              },
              icon: const Icon(Icons.delete, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _layananFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = List<dynamic>.from(snapshot.data!);

        return Column(
          children: [
            AdminPageHeader(
              title: "Data Layanan",
              action: ElevatedButton.icon(
                onPressed: tambahLayanan,
                icon: const Icon(Icons.add),
                label: const Text("Tambah"),
              ),
            ),
            Expanded(
              child: data.isEmpty
                  ? const AdminEmptyState("Belum ada data layanan")
                  : ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (context, i) => _layananCard(data[i]),
                    ),
            ),
          ],
        );
      },
    );
  }
}
