import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_widgets.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  late Future<List<dynamic>> _usersFuture;

  // Lebar kolom tabel
  static const double wNo = 48;
  static const double wEmail = 220;
  static const double wNama = 160;
  static const double wRole = 120;
  static const double wStatus = 90;
  static const double wAksi = 140;

  @override
  void initState() {
    super.initState();
    _usersFuture = getUsers();
  }

  Future<List<dynamic>> getUsers() async {
    final res = await supabase.from('profiles').select();

    return List<dynamic>.from(res);
  }

  Future<void> updateRole(String id, String role) async {
    await supabase.from('profiles').update({'role': role}).eq('id', id);

    setState(() {
      _usersFuture = getUsers();
    });

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Role berhasil diubah")));
  }

  Widget _cell(double width, Widget child) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Align(alignment: Alignment.centerLeft, child: child),
      ),
    );
  }

  Widget _headerRow() {
    final style = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );

    Widget h(double w, String text) => _cell(w, Text(text, style: style));

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          h(wNo, "No"),
          h(wEmail, "Email"),
          h(wNama, "Nama"),
          h(wRole, "Role"),
          h(wStatus, "Status"),
          h(wAksi, "Aksi"),
        ],
      ),
    );
  }

  Widget _actionButton(String label, Color color) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        elevation: 0,
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(fontSize: 10, color: Colors.white),
      ),
    );
  }

  Widget _userRow(int index, Map u) {
    final cellStyle = GoogleFonts.poppins(fontSize: 12);
    final role = u['role']?.toString() ?? "User";

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          _cell(wNo, Text("${index + 1}", style: cellStyle)),
          _cell(
            wEmail,
            Text(
              u['email']?.toString() ?? "-",
              overflow: TextOverflow.ellipsis,
              style: cellStyle,
            ),
          ),
          _cell(
            wNama,
            Text(u['username']?.toString() ?? "-", style: cellStyle),
          ),
          _cell(
            wRole,
            DropdownButton<String>(
              isExpanded: true,
              value: role == "admin" ? "admin" : "User",
              underline: const SizedBox(),
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
              items: const [
                DropdownMenuItem(value: "User", child: Text("User")),
                DropdownMenuItem(value: "admin", child: Text("Admin")),
              ],
              onChanged: (value) async {
                if (value == null) return;

                await updateRole(u['id'].toString(), value);
              },
            ),
          ),
          _cell(
            wStatus,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "Aktif",
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          _cell(
            wAksi,
            Row(
              children: [
                _actionButton("Ubah", AdminUi.primary),
                const SizedBox(width: 6),
                _actionButton("Hapus", Colors.red),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _usersFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final users = List<dynamic>.from(snapshot.data!);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AdminPageHeader(title: "Data User"),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: AdminUi.cardDecoration(radius: 14),
                clipBehavior: Clip.antiAlias,
                child: users.isEmpty
                    ? const AdminEmptyState("Belum ada data user")
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: wNo + wEmail + wNama + wRole + wStatus + wAksi,
                          child: Column(
                            children: [
                              _headerRow(),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: users.length,
                                  itemBuilder: (context, index) =>
                                      _userRow(index, users[index]),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}
