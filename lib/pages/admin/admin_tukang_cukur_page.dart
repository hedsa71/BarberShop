import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_widgets.dart';

class AdminTukangCukurPage extends StatefulWidget {
  const AdminTukangCukurPage({super.key});

  @override
  State<AdminTukangCukurPage> createState() => _AdminTukangCukurPageState();
}

class _AdminTukangCukurPageState extends State<AdminTukangCukurPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  late Future<List<dynamic>> _tukangCukurFuture;

  @override
  void initState() {
    super.initState();
    _tukangCukurFuture = getTukangCukur();
  }

  Future<List<dynamic>> getTukangCukur() async {
    final res = await supabase
        .from('tukang_cukur')
        .select()
        .order('created_at', ascending: false);

    return List<dynamic>.from(res);
  }

  void refresh() {
    setState(() {
      _tukangCukurFuture = getTukangCukur();
    });
  }

  void _snack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> deleteTukangCukur(String id) async {
    await supabase.from('tukang_cukur').delete().eq('id', id);

    refresh();

    if (!mounted) return;

    _snack("Tukang cukur berhasil dihapus");
  }

  /// Dialog form yang dipakai bersama oleh tambah & edit.
  Future<void> _showForm({
    required String title,
    required String submitLabel,
    required TextEditingController namaController,
    required TextEditingController deskripsiController,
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
                  decoration: const InputDecoration(
                    labelText: "Nama Tukang Cukur",
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deskripsiController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: "Deskripsi Keahlian",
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

  Future<void> editTukangCukur(String id, String nama, String deskripsi) async {
    final namaController = TextEditingController(text: nama);
    final deskripsiController = TextEditingController(text: deskripsi);

    await _showForm(
      title: "Edit Tukang Cukur",
      submitLabel: "Simpan",
      namaController: namaController,
      deskripsiController: deskripsiController,
      successMessage: "Tukang cukur berhasil diperbarui",
      onSubmit: () async {
        await supabase
            .from('tukang_cukur')
            .update({
              'nama_tukang_cukur': namaController.text,
              'deskripsi_keahlian': deskripsiController.text,
            })
            .eq('id', id);
      },
    );
  }

  Future<void> tambahTukangCukur() async {
    final namaController = TextEditingController();
    final deskripsiController = TextEditingController();

    await _showForm(
      title: "Tambah Tukang Cukur",
      submitLabel: "Tambah",
      namaController: namaController,
      deskripsiController: deskripsiController,
      successMessage: "Tukang cukur berhasil ditambahkan",
      onSubmit: () async {
        await supabase.from('tukang_cukur').insert({
          'nama_tukang_cukur': namaController.text,
          'deskripsi_keahlian': deskripsiController.text,
        });
      },
    );
  }

  Widget _tukangCard(Map t) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: AdminUi.cardDecoration(),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: const AdminIconBadge(icon: Icons.person),
        title: Text(
          t['nama_tukang_cukur']?.toString() ?? "-",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            t['deskripsi_keahlian']?.toString() ?? "-",
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: "Edit",
              onPressed: () {
                editTukangCukur(
                  t['id'].toString(),
                  t['nama_tukang_cukur'].toString(),
                  t['deskripsi_keahlian']?.toString() ?? '',
                );
              },
              icon: const Icon(Icons.edit, color: Colors.blue),
            ),
            IconButton(
              tooltip: "Hapus",
              onPressed: () async {
                final delete = await showConfirmDelete(
                  context,
                  title: "Hapus Tukang Cukur",
                  message: "Yakin ingin menghapus tukang cukur ini?",
                );

                if (delete) {
                  await deleteTukangCukur(t['id'].toString());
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
      future: _tukangCukurFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = List<dynamic>.from(snapshot.data!);

        return Column(
          children: [
            AdminPageHeader(
              title: "Data Tukang Cukur",
              action: ElevatedButton.icon(
                onPressed: tambahTukangCukur,
                icon: const Icon(Icons.add),
                label: const Text("Tambah"),
              ),
            ),
            Expanded(
              child: data.isEmpty
                  ? const AdminEmptyState("Belum ada data tukang cukur")
                  : ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (context, i) => _tukangCard(data[i]),
                    ),
            ),
          ],
        );
      },
    );
  }
}
