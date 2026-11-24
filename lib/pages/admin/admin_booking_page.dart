import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  Future<void> updateBookingStatus(
    String id,
    String status,
  ) async {
    try {
      await supabase
          .from('bookings')
          .update({
            'status': status,
          })
          .eq('id', id);

      refresh();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Status booking berhasil diperbarui",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Gagal : $e",
          ),
        ),
      );
    }
  }

  Color statusColor(String status) {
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

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _bookingsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              snapshot.error.toString(),
            ),
          );
        }

        final bookings =
            List<dynamic>.from(snapshot.data ?? []);

        if (bookings.isEmpty) {
          return Center(
            child: Text(
              "Belum ada booking",
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final booking = bookings[index];

            return Card(
              margin: const EdgeInsets.only(
                bottom: 16,
              ),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(12),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [

                        Expanded(
                          child: Text(
                            booking[
                                    'nama_pelanggan'] ??
                                '-',
                            style:
                                GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ),

                        Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration:
                              BoxDecoration(
                            color: statusColor(
                              booking['status']
                                      ?.toString() ??
                                  "",
                            ),
                            borderRadius:
                                BorderRadius.circular(
                              20,
                            ),
                          ),
                          child: Text(
                            booking['status']
                                    ?.toString() ??
                                "-",
                            style:
                                GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        const Icon(
                          Icons.content_cut,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          booking['layanan']
                                  ?.toString() ??
                              "-",
                          style:
                              GoogleFonts.poppins(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          booking['tanggal']
                                  ?.toString() ??
                              "-",
                          style:
                              GoogleFonts.poppins(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          booking['jam']
                                  ?.toString() ??
                              "-",
                          style:
                              GoogleFonts.poppins(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    DropdownButtonFormField<String>(
                      initialValue: booking['status']
                              ?.toString() ??
                          "Menunggu",
                      decoration:
                          const InputDecoration(
                        border:
                            OutlineInputBorder(),
                        labelText:
                            "Ubah Status",
                      ),
                      items: const [

                        DropdownMenuItem(
                          value: "Menunggu",
                          child:
                              Text("Menunggu"),
                        ),

                        DropdownMenuItem(
                          value: "Diproses",
                          child:
                              Text("Diproses"),
                        ),

                        DropdownMenuItem(
                          value: "Selesai",
                          child:
                              Text("Selesai"),
                        ),

                        DropdownMenuItem(
                          value:
                              "Dibatalkan",
                          child: Text(
                            "Dibatalkan",
                          ),
                        ),

                      ],
                      onChanged: (value) async {
                        if (value == null) return;

                        await updateBookingStatus(
                          booking['id']
                              .toString(),
                          value,
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
