import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
  // ---------------------------------------------------------------
  // Tema & ukuran
  // ---------------------------------------------------------------
  static const Color primaryBlue = Color(0xff2DB7F5);
  static const Color _bg = Color(0xff0D0D0D);

  // Lebar maksimal konten (agar rapi di web / tablet)
  static const double _contentMax = 760;

  // Jam operasional (dipakai untuk slot waktu dan tampilan)
  static const int _jamBukaMenit = 10 * 60; // 10.00
  static const int _jamTutupMenit = 21 * 60; // 21.00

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

  // Untuk menggulir ke form booking
  final GlobalKey _bookingKey = GlobalKey();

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

  // ---------------------------------------------------------------
  // Utilitas tampilan
  // ---------------------------------------------------------------

  // Notifikasi melayang yang rapi di HP maupun web
  void _toast(String message, {bool error = false}) {
    if (!mounted) return;
    final w = MediaQuery.sizeOf(context).width;
    final side = w > 560 ? (w - 480) / 2 : 16.0;
    final color = error ? Colors.redAccent : primaryBlue;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(side, 0, side, 16),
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
                  message,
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

  Widget _centered(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _contentMax),
        child: child,
      ),
    );
  }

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

  // "05 Desember 2026" (tanpa perlu inisialisasi locale)
  String _tanggalIndonesia(DateTime d) =>
      "${d.day.toString().padLeft(2, '0')} ${_bulan[d.month - 1]} ${d.year}";

  // 600 -> "10.00"
  String _fmtMenit(int total) {
    final h = (total ~/ 60).toString().padLeft(2, '0');
    final m = (total % 60).toString().padLeft(2, '0');
    return '$h.$m';
  }

  // ---------------------------------------------------------------
  // Asisten AI & navigasi
  // ---------------------------------------------------------------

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

    _toast(
      "Form diisi dari rekomendasi asisten. Tinggal pilih tempat, tanggal, dan waktu.",
    );
  }

  Future<void> _openAssistant() async {
    final s = await Navigator.push<AiSuggestion>(
      context,
      MaterialPageRoute(builder: (context) => const AiChatPage()),
    );
    if (s != null && mounted) {
      _applyAiSuggestion(s);
      // Gulir otomatis ke form supaya hasilnya langsung terlihat
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBooking());
    }
  }

  void _scrollToBooking() {
    final ctx = _bookingKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
      alignment: 0.05,
    );
  }

  void _onNavSelected(String v) {
    switch (v) {
      case 'tentang':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TentangPage()),
        );
        break;
      case 'history':
        Navigator.pushNamed(context, '/history');
        break;
      case 'settings':
        Navigator.pushNamed(context, '/settings');
        break;
    }
  }

  // ---------------------------------------------------------------
  // Booking
  // ---------------------------------------------------------------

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
      _toast("Lengkapi semua data dulu!", error: true);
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
    final tanggalDisplay = _tanggalIndonesia(selectedDate!);
    final waktuDisplay = _formatWaktuDisplay(selectedTime!);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    primaryBlue.withOpacity(0.12),
                    const Color(0xff111111),
                  ],
                  stops: const [0, 0.4],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white12),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primaryBlue.withOpacity(0.15),
                        border: Border.all(color: primaryBlue.withOpacity(0.5)),
                      ),
                      child: const Icon(
                        Icons.event_available_rounded,
                        color: primaryBlue,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      "Konfirmasi Booking",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Periksa lagi detail pesananmu",
                      style: GoogleFonts.poppins(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xff131313),
                        border: Border.all(color: Colors.white12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          _buildConfirmationRow(
                            Icons.content_cut,
                            "Layanan",
                            selectedService!,
                          ),
                          _buildConfirmationRow(
                            Icons.person_pin,
                            "Tukang Cukur",
                            selectedBarber!,
                          ),
                          _buildConfirmationRow(
                            Icons.home_rounded,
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
                            Icons.person,
                            "Nama",
                            nameController.text.trim(),
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: primaryBlue.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: primaryBlue.withOpacity(0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: primaryBlue,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "Total",
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            hargaDisplay,
                            style: GoogleFonts.poppins(
                              color: primaryBlue,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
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
                                side: const BorderSide(color: Colors.white38),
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
            ),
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
      builder: (_) =>
          const Center(child: CircularProgressIndicator(color: primaryBlue)),
    );

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        if (mounted) {
          Navigator.pop(context);
          _toast("Silakan login terlebih dahulu", error: true);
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

        _toast(
          slotSudahDiambil
              ? "Jam ini baru saja dipesan orang lain. Silakan pilih jam lain."
              : "Gagal: ${e.message}",
          error: true,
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
        _toast("Gagal: ${e.toString()}", error: true);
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: primaryBlue, size: 18),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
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

  // ---------------------------------------------------------------
  // Tampilan
  // ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        tooltip: "Tanya Asisten",
        onPressed: _openAssistant,
        icon: const Icon(Icons.auto_awesome),
        label: Text(
          "Tanya Asisten",
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. BANNER ATAS (HERO SECTION)
            _buildHero(),

            const SizedBox(height: 20),

            // 2. SECTION PILIH LAYANAN
            _centered(
              LayananSection(
                layananList: layananList,
                isLoading: isLoadingLayanan,
                selectedService: selectedService,
                onSelected: (value) {
                  setState(() => selectedService = value);
                },
              ),
            ),

            const SizedBox(height: 25),

            // 3. FORM INPUT & 4. BUTTON UTAMA
            _centered(
              Container(
                key: _bookingKey,
                child: BookingSection(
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
                  onBranchChanged: (val) =>
                      setState(() => selectedBranch = val),
                  onBarberChanged: (val) => setState(() {
                    selectedBarber = val;
                    selectedTime = null;
                  }),
                  onPickDate: _pickDate,
                  onPickTime: _pickTime,
                  onBookingPressed: prosesBooking,
                ),
              ),
            ),

            // Ruang kosong agar tombol asisten tidak menutupi tombol pesan
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildHero() {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 600;
    final topPad = MediaQuery.paddingOf(context).top;

    return Stack(
      children: [
        // Foto latar + gradasi
        Positioned.fill(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/barber_dashboard.jpg"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.65),
                      Colors.black.withOpacity(0.35),
                      _bg,
                    ],
                    stops: const [0, 0.55, 1],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Isi (dipusatkan, selaras dengan section di bawahnya)
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: _contentMax,
              minHeight: wide ? 380 : 400,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, topPad + 16, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNav(wide),
                  SizedBox(height: wide ? 72 : 56),
                  Text(
                    "LOOK GOOD, FEEL GOOD",
                    style: GoogleFonts.poppins(
                      color: primaryBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "CLASSIC CUTS\nMODERN STYLE",
                    style: GoogleFonts.bebasNeue(
                      color: Colors.white,
                      fontSize: wide ? 52 : 38,
                      height: 1.05,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Text(
                      "Hayvan Barber.id siap memberikan potongan terbaik untuk gaya terbaik kalian.",
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _scrollToBooking,
                        icon: const Icon(
                          Icons.event_available_rounded,
                          size: 18,
                        ),
                        label: Text(
                          "Booking Sekarang",
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white38),
                          backgroundColor: Colors.black26,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _openAssistant,
                        icon: const Icon(
                          Icons.auto_awesome,
                          size: 17,
                          color: primaryBlue,
                        ),
                        label: Text(
                          "Tanya Asisten",
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _heroChip(
                        Icons.schedule_rounded,
                        "Buka ${_fmtMenit(_jamBukaMenit)} – ${_fmtMenit(_jamTutupMenit)}",
                      ),
                      if (!isLoadingLayanan && layananList.isNotEmpty)
                        _heroChip(
                          Icons.content_cut_rounded,
                          "${layananList.length} layanan",
                        ),
                      if (!isLoadingTukangCukur && tukangCukurList.isNotEmpty)
                        _heroChip(
                          Icons.groups_rounded,
                          "${tukangCukurList.length} tukang cukur",
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: primaryBlue),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildNav(bool wide) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Image.asset(
          "assets/images/logo.jpg",
          height: 44,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Row(
              children: [
                const Icon(Icons.content_cut, color: primaryBlue, size: 26),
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
        if (wide)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _navLink("BERANDA", active: true),
              _navLink("TENTANG", onTap: () => _onNavSelected('tentang')),
              _navLink("HISTORY", onTap: () => _onNavSelected('history')),
              _navLink("SETTING", onTap: () => _onNavSelected('settings')),
            ],
          )
        else
          PopupMenuButton<String>(
            tooltip: "Menu",
            color: const Color(0xff171717),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: _onNavSelected,
            itemBuilder: (_) => [
              _menuItem('tentang', Icons.info_outline, "Tentang"),
              _menuItem('history', Icons.history_rounded, "History"),
              _menuItem('settings', Icons.settings_outlined, "Setting"),
            ],
            child: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: Colors.black38,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(
                Icons.menu_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
      ],
    );
  }

  Widget _navLink(String label, {bool active = false, VoidCallback? onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: active ? primaryBlue : Colors.white70,
            fontSize: 11,
            fontWeight: active ? FontWeight.bold : FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String label) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: primaryBlue),
          const SizedBox(width: 10),
          Text(
            label,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // Pemilih tanggal & waktu
  // ---------------------------------------------------------------

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      // Tema gelap supaya serasi dengan aplikasi
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: primaryBlue,
            onPrimary: Colors.white,
            surface: Color(0xff171717),
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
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
      _toast(
        "Pilih layanan, tanggal, dan tukang cukur terlebih dahulu",
        error: true,
      );
      return;
    }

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

    final slots = <Map<String, dynamic>>[];
    for (
      int start = _jamBukaMenit;
      start + durasi <= _jamTutupMenit;
      start += durasi
    ) {
      final end = start + durasi;
      final bentrok = occupiedRanges.any((r) => start < r[1] && end > r[0]);
      slots.add({'start': start, 'available': !bentrok});
    }

    if (!mounted) return;

    final pickedMinutes = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xff111111),
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _buildTimeSheet(sheetContext, slots, durasi),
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

  Widget _buildTimeSheet(
    BuildContext sheetContext,
    List<Map<String, dynamic>> slots,
    int durasi,
  ) {
    // Kelompokkan slot: Pagi, Siang, Sore, Malam
    final groups = <String, List<Map<String, dynamic>>>{
      'Pagi': [],
      'Siang': [],
      'Sore': [],
      'Malam': [],
    };
    for (final slot in slots) {
      final start = slot['start'] as int;
      final key = start < 12 * 60
          ? 'Pagi'
          : start < 15 * 60
          ? 'Siang'
          : start < 18 * 60
          ? 'Sore'
          : 'Malam';
      groups[key]!.add(slot);
    }

    final semuaPenuh =
        slots.isNotEmpty && slots.every((s) => s['available'] == false);
    final selectedMinutes = selectedTime == null
        ? null
        : selectedTime!.hour * 60 + selectedTime!.minute;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Pilih Waktu",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _sheetChip(Icons.timelapse_rounded, "$durasi menit"),
                _sheetChip(Icons.person_pin, selectedBarber ?? '-'),
                _sheetChip(
                  Icons.calendar_month,
                  selectedDate == null ? '-' : _tanggalIndonesia(selectedDate!),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _legendDot(primaryBlue.withOpacity(0.6), "Tersedia"),
                const SizedBox(width: 16),
                _legendDot(Colors.white24, "Terisi"),
              ],
            ),
            const SizedBox(height: 18),
            if (slots.isEmpty)
              Text(
                "Tidak ada slot tersedia untuk durasi layanan ini",
                style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
              )
            else if (semuaPenuh)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.event_busy_rounded,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Semua slot hari ini sudah terisi. Coba tanggal lain atau pilih tukang cukur lain.",
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            for (final entry in groups.entries)
              if (entry.value.isNotEmpty) ...[
                Text(
                  entry.key.toUpperCase(),
                  style: GoogleFonts.poppins(
                    color: Colors.white54,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: entry.value.map((slot) {
                    final start = slot['start'] as int;
                    return _slotChip(
                      start: start,
                      available: slot['available'] as bool,
                      selected: selectedMinutes == start,
                      onTap: () => Navigator.pop(sheetContext, start),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
              ],
          ],
        ),
      ),
    );
  }

  Widget _sheetChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: primaryBlue),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
        ),
      ],
    );
  }

  Widget _slotChip({
    required int start,
    required bool available,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: available ? onTap : null,
      child: Container(
        width: 74,
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? primaryBlue
              : available
              ? const Color(0xff131313)
              : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? primaryBlue
                : available
                ? primaryBlue.withOpacity(0.6)
                : Colors.white12,
          ),
        ),
        child: Text(
          _fmtMenit(start),
          style: GoogleFonts.poppins(
            color: available ? Colors.white : Colors.white30,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            decoration: available ? null : TextDecoration.lineThrough,
          ),
        ),
      ),
    );
  }
}
