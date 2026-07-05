import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  late Future<List<dynamic>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = getUsers();
  }

  Future<List<dynamic>> getUsers() async {
    final res = await supabase.from('profiles').select();

    return List<dynamic>.from(res);
  }

  Future<void> updateRole(
    String id,
    String role,
  ) async {
    await supabase
        .from('profiles')
        .update({
          'role': role,
        })
        .eq('id', id);

    setState(() {
      _usersFuture = getUsers();
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Role berhasil diubah",
        ),
      ),
    );
  }

  Widget divider() {
    return Container(
      width: 1,
      height: 42,
      color: Colors.black12,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _usersFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final users =
            List<dynamic>.from(snapshot.data!);

        const double wNo = 40;
        const double wEmail = 220;
        const double wNama = 160;
        const double wRole = 120;
        const double wStatus = 90;
        const double wAksi = 130;

        final headerStyle = GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        );

        final cellStyle = GoogleFonts.poppins(
          fontSize: 12,
        );

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color:
                    Colors.black.withOpacity(.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                "Data User",
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 20),

              SingleChildScrollView(
                scrollDirection:
                    Axis.horizontal,
                child: Column(
                  children: [

                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.black12,
                        ),
                      ),
                      child: Row(
                        children: [

                          SizedBox(
                            width: wNo,
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(
                                8,
                              ),
                              child: Text(
                                "No",
                                style:
                                    headerStyle,
                              ),
                            ),
                          ),

                          divider(),

                          SizedBox(
                            width: wEmail,
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(
                                8,
                              ),
                              child: Text(
                                "Email",
                                style:
                                    headerStyle,
                              ),
                            ),
                          ),

                          divider(),

                          SizedBox(
                            width: wNama,
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(
                                8,
                              ),
                              child: Text(
                                "Nama",
                                style:
                                    headerStyle,
                              ),
                            ),
                          ),

                          divider(),

                          SizedBox(
                            width: wRole,
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(
                                8,
                              ),
                              child: Text(
                                "Role",
                                style:
                                    headerStyle,
                              ),
                            ),
                          ),

                          divider(),

                          SizedBox(
                            width: wStatus,
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(
                                8,
                              ),
                              child: Text(
                                "Status",
                                style:
                                    headerStyle,
                              ),
                            ),
                          ),

                          divider(),

                          SizedBox(
                            width: wAksi,
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(
                                8,
                              ),
                              child: Text(
                                "Aksi",
                                style:
                                    headerStyle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Column(
                      children: List.generate(
                        users.length,
                        (index) {
                          final u =
                              users[index];

                          final role =
                              u['role']
                                      ?.toString() ??
                                  "User";

                          return Container(
                            decoration:
                                const BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color:
                                      Colors.black12,
                                ),
                                right: BorderSide(
                                  color:
                                      Colors.black12,
                                ),
                                bottom:
                                    BorderSide(
                                  color:
                                      Colors.black12,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [

                                SizedBox(
                                  width: wNo,
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.all(
                                      8,
                                    ),
                                    child: Text(
                                      "${index + 1}",
                                      style:
                                          cellStyle,
                                    ),
                                  ),
                                ),

                                divider(),

                                SizedBox(
                                  width:
                                      wEmail,
                                  child:
                                      Padding(
                                    padding:
                                        const EdgeInsets.all(
                                      8,
                                    ),
                                    child: Text(
                                      u['email']
                                              ?.toString() ??
                                          "-",
                                      overflow:
                                          TextOverflow
                                              .ellipsis,
                                      style:
                                          cellStyle,
                                    ),
                                  ),
                                ),

                                divider(),

                                SizedBox(
                                  width:
                                      wNama,
                                  child:
                                      Padding(
                                    padding:
                                        const EdgeInsets.all(
                                      8,
                                    ),
                                    child: Text(
                                      u['username']
                                              ?.toString() ??
                                          "-",
                                      style:
                                          cellStyle,
                                    ),
                                  ),
                                ),
                                                                divider(),

                                SizedBox(
                                  width: wRole,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: DropdownButton<String>(
                                      isExpanded: true,
                                      value: role == "admin"
                                          ? "admin"
                                          : "User",
                                      underline: const SizedBox(),
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                          value: "User",
                                          child: Text("User"),
                                        ),
                                        DropdownMenuItem(
                                          value: "admin",
                                          child: Text("Admin"),
                                        ),
                                      ],
                                      onChanged: (value) async {
                                        if (value == null) return;

                                        await updateRole(
                                          u['id'].toString(),
                                          value,
                                        );
                                      },
                                    ),
                                  ),
                                ),

                                divider(),

                                SizedBox(
                                  width: wStatus,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        borderRadius:
                                            BorderRadius.circular(4),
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
                                ),

                                divider(),

                                SizedBox(
                                  width: wAksi,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      children: [
                                        ElevatedButton(
                                          onPressed: () {},
                                          style:
                                              ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xff2DB7F5),
                                            minimumSize: Size.zero,
                                            padding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                            elevation: 0,
                                          ),
                                          child: Text(
                                            "Ubah",
                                            style:
                                                GoogleFonts.poppins(
                                              fontSize: 10,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(width: 6),

                                        ElevatedButton(
                                          onPressed: () {},
                                          style:
                                              ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.red,
                                            minimumSize: Size.zero,
                                            padding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                            elevation: 0,
                                          ),
                                          child: Text(
                                            "Hapus",
                                            style:
                                                GoogleFonts.poppins(
                                              fontSize: 10,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}