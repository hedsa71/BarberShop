import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  Future<void> deleteTukangCukur(String id) async {
    await supabase.from('tukang_cukur').delete().eq('id', id);

    refresh();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Tukang cukur berhasil dihapus")),
    );
  }

  Future<void> editTukangCukur(String id, String nama, String deskripsi) async {
    final namaController = TextEditingController(text: nama);
    final deskripsiController = TextEditingController(text: deskripsi);

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Edit Tukang Cukur"),
          content: Column(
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
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () async {
                await supabase
                    .from('tukang_cukur')
                    .update({
                      'nama_tukang_cukur': namaController.text,
                      'deskripsi_keahlian': deskripsiController.text,
                    })
                    .eq('id', id);

                if (mounted) {
                  Navigator.pop(context);
                }

                refresh();

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Tukang cukur berhasil diperbarui"),
                  ),
                );
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  Future<void> tambahTukangCukur() async {
    final namaController = TextEditingController();
    final deskripsiController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Tambah Tukang Cukur"),
          content: Column(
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
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () async {
                await supabase.from('tukang_cukur').insert({
                  'nama_tukang_cukur': namaController.text,
                  'deskripsi_keahlian': deskripsiController.text,
                });

                if (mounted) {
                  Navigator.pop(context);
                }

                refresh();

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Tukang cukur berhasil ditambahkan"),
                  ),
                );
              },
              child: const Text("Tambah"),
            ),
          ],
        );
      },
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Data Tukang Cukur",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: tambahTukangCukur,
                  icon: const Icon(Icons.add),
                  label: const Text("Tambah"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: data.isEmpty
                  ? Center(
                      child: Text(
                        "Belum ada data tukang cukur",
                        style: GoogleFonts.poppins(color: Colors.black54),
                      ),
                    )
                  : ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (context, i) {
                        final t = data[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 14),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.withOpacity(.1),
                              child: const Icon(
                                Icons.person,
                                color: Colors.blue,
                              ),
                            ),
                            title: Text(
                              t['nama_tukang_cukur']?.toString() ?? "-",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                t['deskripsi_keahlian']?.toString() ?? "-",
                                style: GoogleFonts.poppins(
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    editTukangCukur(
                                      t['id'].toString(),
                                      t['nama_tukang_cukur'].toString(),
                                      t['deskripsi_keahlian']?.toString() ?? '',
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    final delete = await showDialog<bool>(
                                      context: context,
                                      builder: (_) {
                                        return AlertDialog(
                                          title: const Text(
                                            "Hapus Tukang Cukur",
                                          ),
                                          content: const Text(
                                            "Yakin ingin menghapus tukang cukur ini?",
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context, false);
                                              },
                                              child: const Text("Batal"),
                                            ),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red,
                                              ),
                                              onPressed: () {
                                                Navigator.pop(context, true);
                                              },
                                              child: const Text("Hapus"),
                                            ),
                                          ],
                                        );
                                      },
                                    );

                                    if (delete == true) {
                                      await deleteTukangCukur(
                                        t['id'].toString(),
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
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
        );
      },
    );
  }
}
