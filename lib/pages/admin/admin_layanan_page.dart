import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  Future<void> deleteLayanan(String id) async {
    await supabase.from('layanan').delete().eq('id', id);

    refresh();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Layanan berhasil dihapus")));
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

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Edit Layanan"),
          content: Column(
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
                decoration: const InputDecoration(labelText: "Durasi (menit)"),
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
                    .from('layanan')
                    .update({
                      'nama_layanan': namaController.text,
                      'harga': int.parse(hargaController.text),
                      'durasi': int.parse(durasiController.text),
                    })
                    .eq('id', id);

                if (mounted) {
                  Navigator.pop(context);
                }

                refresh();

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Layanan berhasil diperbarui")),
                );
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  Future<void> tambahLayanan() async {
    final namaController = TextEditingController();

    final hargaController = TextEditingController();

    final durasiController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Tambah Layanan"),
          content: Column(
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
                decoration: const InputDecoration(labelText: "Durasi (menit)"),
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
                await supabase.from('layanan').insert({
                  'nama_layanan': namaController.text,
                  'harga': int.parse(hargaController.text),
                  'durasi': int.parse(durasiController.text),
                });

                if (mounted) {
                  Navigator.pop(context);
                }

                refresh();

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Layanan berhasil ditambahkan")),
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
      future: _layananFuture,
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
                  "Data Layanan",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                ElevatedButton.icon(
                  onPressed: tambahLayanan,
                  icon: const Icon(Icons.add),
                  label: const Text("Tambah"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: data.length,
                itemBuilder: (context, i) {
                  final l = data[i];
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
                          Icons.content_cut,
                          color: Colors.blue,
                        ),
                      ),

                      title: Text(
                        l['nama_layanan']?.toString() ?? "-",
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),

                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          "Rp ${l['harga']} • ${l['durasi'] ?? '-'} Menit",
                          style: GoogleFonts.poppins(color: Colors.black54),
                        ),
                      ),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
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
                            onPressed: () async {
                              final delete = await showDialog<bool>(
                                context: context,
                                builder: (_) {
                                  return AlertDialog(
                                    title: const Text("Hapus Layanan"),
                                    content: const Text(
                                      "Yakin ingin menghapus layanan ini?",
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
                                await deleteLayanan(l['id'].toString());
                              }
                            },
                            icon: const Icon(Icons.delete, color: Colors.red),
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
