import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'ai_chat_page.dart';
import 'booking_success_page.dart';
import 'tentang_page.dart';
import 'layanan_section.dart';
import 'booking_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Tambahan Supabase
  final supabase = Supabase.instance.client;

  // Controller untuk Form Booking
  final nameController = TextEditingController();
  String? selectedService;
  String? selectedBranch;
  String? selectedBarber;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  String userNoHp = '';

  bool isLoadingData = true;

  // Data layanan (nama & harga) diambil langsung dari Supabase
  List<Map<String, dynamic>> layananList = [];
  bool isLoadingLayanan = true;

  // Data tukang cukur (nama & deskripsi keahlian) dari Supabase
  List<Map<String, dynamic>> tukangCukurList = [];
  bool isLoadingTukangCukur = true;

  @override
  void initState() {
    super.initState();
    _getLoggedInUser();
    _getLayananData();
    _getTukangCukurData();
  }

  // Mengambil daftar tukang cukur (nama & deskripsi keahlian) dari Supabase
  Future<void> _getTukangCukurData() async {
    try {
      final data = await supabase
          .from('tukang_cukur')
          .select('nama_tukang_cukur, deskripsi_keahlian');

      setState(() {
        tukangCukurList = List<Map<String, dynamic>>.from(data);
        isLoadingTukangCukur = false;
      });
    } catch (e) {
      setState(() => isLoadingTukangCukur = false);
    }
  }

  // Mengambil daftar layanan (nama & harga) dari Supabase
  Future<void> _getLayananData() async {
    try {
      final data = await supabase
          .from('layanan')
          .select('nama_layanan, harga, durasi');

      setState(() {
        layananList = List<Map<String, dynamic>>.from(data);
        isLoadingLayanan = false;
      });
    } catch (e) {
      setState(() => isLoadingLayanan = false);
    }
  }

  // Mengambil nama user yang login otomatis dari database Supabase
  Future<void> _getLoggedInUser() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final data = await supabase
            .from('profiles')
            .select('nama, no_hp')
            .eq('id', user.id)
            .single();

        setState(() {
          nameController.text = data['nama'] ?? "";
          userNoHp = data['no_hp'] ?? "";
          isLoadingData = false;
        });
      } else {
        setState(() => isLoadingData = false);
      }
    } catch (e) {
      setState(() => isLoadingData = false);
    }
  }

  // Ambil durasi (menit) dari layanan yang sedang dipilih
  int _getDurasiForSelectedService() {
    final match = layananList.firstWhere(
      (e) => e['nama_layanan']?.toString() == selectedService,
      orElse: () => {},
    );
    return int.tryParse(match['durasi']?.toString() ?? '') ?? 30;
  }

  // Mendukung format baru "HH:mm" dan format lama "hh:mm AM/PM"
  int? _parseJamToMinutes(String jam) {
    final match = RegExp(
      r'^\s*(\d{1,2})[:.](\d{2})\s*([AaPp][Mm])?\s*$',
    ).firstMatch(jam);
    if (match == null) return null;

    var h = int.tryParse(match.group(1)!);
    final m = int.tryParse(match.group(2)!);
    if (h == null || m == null) return null;

    final period = match.group(3)?.toLowerCase();
    if (period == 'pm' && h < 12) h += 12;
    if (period == 'am' && h == 12) h = 0;

    return h * 60 + m;
  }

  // Mengisi form dari rekomendasi Asisten AI
  void _applyAiSuggestion(AiSuggestion s) {
    final layananValid =
        s.layananNama != null &&
        layananList.any((e) => e['nama_layanan']?.toString() == s.layananNama);
    final tukangValid =
        s.tukangNama != null &&
        tukangCukurList.any(
          (e) => e['nama_tukang_cukur']?.toString() == s.tukangNama,
        );

    if (!layananValid && !tukangValid) return;

    setState(() {
      if (layananValid) selectedService = s.layananNama;
      if (tukangValid) selectedBarber = s.tukangNama;
      selectedTime = null; // slot waktu tergantung layanan dan tukang
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Form diisi dari rekomendasi asisten. Tinggal pilih tempat, tanggal, dan waktu.",
        ),
      ),
    );
  }

  // Fungsi untuk memproses booking ke Supabase
  void prosesBooking() async {
    debugPrint("=== prosesBooking() called ===");
    debugPrint("  name      : '${nameController.text}'");
    debugPrint("  service   : $selectedService");
    debugPrint("  branch    : $selectedBranch");
    debugPrint("  barber    : $selectedBarber");
    debugPrint("  date      : $selectedDate");
    debugPrint("  time      : $selectedTime");

    if (nameController.text.isEmpty ||
        selectedService == null ||
        selectedBranch == null ||
        selectedBarber == null ||
        selectedDate == null ||
        selectedTime == null) {
      debugPrint("  VALIDATION FAILED — null fields:");
      debugPrint("    name empty   : ${nameController.text.isEmpty}");
      debugPrint("    service null : ${selectedService == null}");
      debugPrint("    branch null  : ${selectedBranch == null}");
      debugPrint("    barber null  : ${selectedBarber == null}");
      debugPrint("    date null    : ${selectedDate == null}");
      debugPrint("    time null    : ${selectedTime == null}");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lengkapi semua data dulu!")),
      );
      return;
    }

    debugPrint("  validation passed — fetching harga...");

    String hargaDisplay = '-';
    try {
      final layananData = await supabase
          .from('layanan')
          .select('harga')
          .eq('nama_layanan', selectedService!)
          .maybeSingle();

      debugPrint("  layananData: $layananData");

      if (layananData != null && layananData['harga'] != null) {
        hargaDisplay = _formatRupiah(layananData['harga']);
      }
    } catch (e) {
      debugPrint("  EXCEPTION fetching harga: $e");
    }

    debugPrint("  hargaDisplay: $hargaDisplay — mounted: $mounted");

    if (!mounted) return;

    debugPrint("  calling _showBookingConfirmationDialog...");
    _showBookingConfirmationDialog(hargaDisplay);
  }

  void _showBookingConfirmationDialog(String hargaDisplay) {
    const primaryBlue = Color(0xff2DB7F5);
    final tanggalDisplay = DateFormat('dd MMMM yyyy').format(selectedDate!);
    final waktuDisplay = _formatWaktuDisplay(selectedTime!);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 28),
                padding: const EdgeInsets.fromLTRB(20, 44, 20, 20),
                decoration: BoxDecoration(
                  color: const Color(0xff111111),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "KONFIRMASI BOOKING",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white24),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          _buildConfirmationRow(
                            Icons.person,
                            "Nama",
                            nameController.text.trim(),
                          ),
                          _buildConfirmationRow(
                            Icons.content_cut,
                            "Layanan",
                            selectedService!,
                          ),
                          _buildConfirmationRow(
                            Icons.home,
                            "Tempat",
                            selectedBranch!,
                          ),
                          _buildConfirmationRow(
                            Icons.calendar_month,
                            "Tanggal",
                            tanggalDisplay,
                          ),
                          _buildConfirmationRow(
                            Icons.access_time,
                            "Waktu",
                            waktuDisplay,
                          ),
                          _buildConfirmationRow(
                            Icons.monetization_on,
                            "Harga",
                            hargaDisplay,
                          ),
                          _buildConfirmationRow(
                            Icons.person_pin,
                            "Tukang Cukur",
                            selectedBarber!,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.white54),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text(
                                "BATAL",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () {
                                Navigator.pop(dialogContext);
                                _executeBooking();
                              },
                              child: Text(
                                "KONFIRMASI",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: primaryBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.calendar_today,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _executeBooking() async {
    // Tampilkan loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Silakan login terlebih dahulu")),
          );
        }
        return;
      }

      final insertData = {
        'user_id': user.id,
        'nama_pelanggan': nameController.text.trim(),
        'no_hp': userNoHp,
        'layanan': selectedService,
        'tempat': selectedBranch,
        'tukang_cukur': selectedBarber,
        'tanggal':
            "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}",
        'jam':
            "${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}",
        'durasi_menit': _getDurasiForSelectedService(),
        'status': 'Menunggu',
      };

      debugPrint("Booking insert start");
      debugPrint(insertData.toString());

      // KIRIM KE SUPABASE
      final booking = await supabase
          .from('bookings')
          .insert(insertData)
          .select()
          .single();

      debugPrint("Insert success");
      debugPrint(booking.toString());

      final layananData = await supabase
          .from('layanan')
          .select('harga')
          .eq('nama_layanan', selectedService!)
          .maybeSingle();

      final hargaFromDb = layananData != null && layananData['harga'] != null
          ? 'Rp ${layananData['harga']}'
          : '-';

      if (mounted) {
        Navigator.pop(context); // Tutup loading
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const BookingSuccessPage(),
            settings: RouteSettings(
              arguments: {
                'nama': booking['nama_pelanggan']?.toString() ?? '-',
                'layanan': booking['layanan']?.toString() ?? '-',
                'tempat': booking['tempat']?.toString() ?? '-',
                'tanggal': booking['tanggal']?.toString() ?? '-',
                'waktu': booking['jam']?.toString() ?? '-',
                'harga': hargaFromDb,
                'barber': booking['tukang_cukur']?.toString() ?? '-',
              },
            ),
          ),
        );
      }
    } on PostgrestException catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        Navigator.pop(context); // Tutup loading

        final slotSudahDiambil = e.code == '23505';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              slotSudahDiambil
                  ? "Jam ini baru saja dipesan orang lain. Silakan pilih jam lain."
                  : "Gagal: ${e.message}",
            ),
          ),
        );

        if (slotSudahDiambil) {
          setState(() => selectedTime = null);
        }
      }
    } catch (e, st) {
      debugPrint(e.toString());
      debugPrint(st.toString());
      if (mounted) {
        Navigator.pop(context); // Tutup loading
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal: ${e.toString()}")));
      }
    }
  }

  String _formatRupiah(dynamic harga) {
    final n = int.tryParse(harga.toString()) ?? 0;
    final digits = n.toString();
    final formatted = digits.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return 'Rp. $formatted';
  }

  String _formatWaktuDisplay(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h.$m';
  }

  Widget _buildConfirmationRow(
    IconData icon,
    String title,
    String value, {
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xff2DB7F5), size: 18),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  // --- UI START (PERSIS SAMA DENGAN YG LU KASIH) ---
  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xff2DB7F5);

    return Scaffold(
      backgroundColor: const Color(0xff0D0D0D),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryBlue,
        tooltip: "Tanya Asisten",
        onPressed: () async {
          final s = await Navigator.push<AiSuggestion>(
            context,
            MaterialPageRoute(builder: (context) => const AiChatPage()),
          );
          if (s != null && mounted) _applyAiSuggestion(s);
        },
        child: const Icon(Icons.auto_awesome, color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. BANNER ATAS (HERO SECTION)
            Stack(
              children: [
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/images/barber_dashboard.jpg"),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.4),
                        const Color(0xff0D0D0D),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 36,
                  left: 20,
                  right: 20,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        "assets/images/logo.jpg",
                        height: 48,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Row(
                            children: [
                              Icon(
                                Icons.content_cut,
                                color: primaryBlue,
                                size: 26,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "HAYVAN",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      Row(
                        children: [
                          Text(
                            "BERANDA",
                            style: GoogleFonts.poppins(
                              color: primaryBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const TentangPage(),
                                ),
                              );
                            },
                            child: Text(
                              "TENTANG",
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, '/history');
                            },
                            child: Text(
                              "HISTORY",
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, '/settings');
                            },
                            child: Text(
                              "SETTING",
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "LOOK GOOD, FEEL GOOD",
                        style: GoogleFonts.poppins(
                          color: primaryBlue,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        "CLASSIC CUTS\nMODERN STYLE",
                        style: GoogleFonts.bebasNeue(
                          color: Colors.white,
                          fontSize: 32,
                          height: 1.1,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Hayvan Barber.id siap memberikan potongan terbaik untuk gaya terbaik kalian.",
                        style: GoogleFonts.poppins(
                          color: Colors.white54,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 2. SECTION PILIH LAYANAN
            LayananSection(
              layananList: layananList,
              isLoading: isLoadingLayanan,
              selectedService: selectedService,
              onSelected: (value) {
                setState(() => selectedService = value);
              },
            ),

            const SizedBox(height: 25),

            // 3. FORM INPUT & 4. BUTTON UTAMA
            BookingSection(
              nameController: nameController,
              serviceItems: layananList
                  .map((e) => e['nama_layanan'].toString())
                  .toList(),
              tukangCukurList: tukangCukurList,
              selectedService: selectedService,
              selectedBranch: selectedBranch,
              selectedBarber: selectedBarber,
              selectedDate: selectedDate,
              selectedTime: selectedTime,
              onServiceChanged: (val) => setState(() {
                selectedService = val;
                selectedTime = null;
              }),
              onBranchChanged: (val) => setState(() => selectedBranch = val),
              onBarberChanged: (val) => setState(() {
                selectedBarber = val;
                selectedTime = null;
              }),
              onPickDate: _pickDate,
              onPickTime: _pickTime,
              onBookingPressed: prosesBooking,
            ),

            // Ruang kosong agar tombol asisten tidak menutupi tombol pesan
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
        selectedTime = null; // reset karena slot tergantung tanggal
      });
    }
  }

  // Menampilkan pilihan slot waktu yang tersedia sesuai barber, tanggal,
  // dan durasi layanan yang dipilih. Slot yang sudah dibooking barber lain
  // pada rentang waktu yang sama akan dinonaktifkan.
  Future<void> _pickTime() async {
    if (selectedService == null ||
        selectedDate == null ||
        selectedBarber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Pilih layanan, tanggal, dan tukang cukur terlebih dahulu",
          ),
        ),
      );
      return;
    }

    const primaryBlue = Color(0xff2DB7F5);
    final durasi = _getDurasiForSelectedService();
    final tanggalStr =
        "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}";

    List<Map<String, dynamic>> existingBookings = [];
    try {
      final data = await supabase
          .from('bookings')
          .select('jam, durasi_menit')
          .eq('tanggal', tanggalStr)
          .eq('tukang_cukur', selectedBarber!);
      existingBookings = List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint("Gagal ambil jadwal barber: $e");
    }

    // Rentang menit yang sudah terpakai oleh booking lain barber ini
    final occupiedRanges = <List<int>>[];
    for (final b in existingBookings) {
      final jamStr = b['jam']?.toString();
      if (jamStr == null) continue;
      final startMinutes = _parseJamToMinutes(jamStr);
      if (startMinutes == null) continue;
      final existingDurasi =
          int.tryParse(b['durasi_menit']?.toString() ?? '') ?? 30;
      occupiedRanges.add([startMinutes, startMinutes + existingDurasi]);
    }

    const jamBukaMenit = 10 * 60; // 10.00
    const jamTutupMenit = 21 * 60; // 21.00

    final slots = <Map<String, dynamic>>[];
    for (
      int start = jamBukaMenit;
      start + durasi <= jamTutupMenit;
      start += durasi
    ) {
      final end = start + durasi;
      final bentrok = occupiedRanges.any((r) => start < r[1] && end > r[0]);
      slots.add({'start': start, 'available': !bentrok});
    }

    if (!mounted) return;

    final pickedMinutes = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xff111111),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Pilih Waktu ($durasi Menit)",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Tukang Cukur: $selectedBarber",
                style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 16),
              if (slots.isEmpty)
                Text(
                  "Tidak ada slot tersedia untuk durasi layanan ini",
                  style: GoogleFonts.poppins(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                )
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: slots.map((slot) {
                    final start = slot['start'] as int;
                    final available = slot['available'] as bool;
                    final h = (start ~/ 60).toString().padLeft(2, '0');
                    final m = (start % 60).toString().padLeft(2, '0');

                    return GestureDetector(
                      onTap: available
                          ? () => Navigator.pop(sheetContext, start)
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: available
                              ? const Color(0xff131313)
                              : Colors.white10,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: available ? primaryBlue : Colors.white24,
                          ),
                        ),
                        child: Text(
                          "$h.$m",
                          style: GoogleFonts.poppins(
                            color: available ? Colors.white : Colors.white38,
                            fontSize: 13,
                            decoration: available
                                ? null
                                : TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );

    if (pickedMinutes != null) {
      setState(() {
        selectedTime = TimeOfDay(
          hour: pickedMinutes ~/ 60,
          minute: pickedMinutes % 60,
        );
      });
    }
  }
}
