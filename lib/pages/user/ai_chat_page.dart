import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ===================================================================
// Model
// ===================================================================

/// Rekomendasi dari AI (sudah dicocokkan dengan data database di server).
/// Dikirim ke halaman booking lewat [AiChatPage.onBook] atau Navigator.pop.
class AiSuggestion {
  final dynamic layananId;
  final String? layananNama;
  final num? harga;
  final num? durasi;
  final dynamic tukangId;
  final String? tukangNama;

  const AiSuggestion({
    this.layananId,
    this.layananNama,
    this.harga,
    this.durasi,
    this.tukangId,
    this.tukangNama,
  });

  bool get isEmpty => layananNama == null && tukangNama == null;

  factory AiSuggestion.fromJson(Map<String, dynamic> j) {
    final l = j['layanan'] is Map
        ? Map<String, dynamic>.from(j['layanan'])
        : null;
    final t = j['tukang'] is Map
        ? Map<String, dynamic>.from(j['tukang'])
        : null;
    return AiSuggestion(
      layananId: l?['id'],
      layananNama: l?['nama']?.toString(),
      harga: l?['harga'] is num ? l!['harga'] as num : null,
      durasi: l?['durasi'] is num ? l!['durasi'] as num : null,
      tukangId: t?['id'],
      tukangNama: t?['nama']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'layanan': layananNama == null
        ? null
        : {
            'id': layananId,
            'nama': layananNama,
            'harga': harga,
            'durasi': durasi,
          },
    'tukang': tukangNama == null ? null : {'id': tukangId, 'nama': tukangNama},
  };
}

class _ChatMessage {
  final String role; // 'user' atau 'model'
  final String text;
  final bool isError;
  final Uint8List? image;
  final String? imageMime;
  final bool hadImage; // foto pernah dikirim tapi tidak disimpan (riwayat lama)
  final AiSuggestion? suggestion;
  final List<String> quickReplies;

  int? dbId;
  int rating = 0; // 1 = suka, -1 = tidak suka
  bool shouldAnimate;
  bool animateIn; // true = pesan baru, jalankan animasi muncul sekali

  _ChatMessage(
    this.role,
    this.text, {
    this.isError = false,
    this.image,
    this.imageMime,
    this.hadImage = false,
    this.suggestion,
    this.quickReplies = const [],
    this.shouldAnimate = false,
    this.animateIn = false,
    this.dbId,
  });
}

// ===================================================================
// Efek mengetik
// ===================================================================

List<InlineSpan> _truncateSpans(List<InlineSpan> spans, int n) {
  final out = <InlineSpan>[];
  var left = n;
  for (final s in spans) {
    if (s is! TextSpan) continue;
    if (left <= 0) break;
    final t = s.text ?? '';
    if (t.length <= left) {
      out.add(s);
      left -= t.length;
    } else {
      out.add(TextSpan(text: t.substring(0, left), style: s.style));
      left = 0;
    }
  }
  return out;
}

class _TypewriterText extends StatefulWidget {
  final List<InlineSpan> spans;
  final bool animate;
  final VoidCallback onTick;
  final VoidCallback onDone;

  const _TypewriterText({
    required this.spans,
    required this.animate,
    required this.onTick,
    required this.onDone,
  });

  @override
  State<_TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<_TypewriterText> {
  Timer? _timer;
  int _shown = 0;
  late final int _total;

  @override
  void initState() {
    super.initState();
    _total = widget.spans.whereType<TextSpan>().fold<int>(
      0,
      (a, s) => a + (s.text?.length ?? 0),
    );

    if (!widget.animate || _total == 0) {
      _shown = _total;
      return;
    }

    _timer = Timer.periodic(const Duration(milliseconds: 16), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _shown = math.min(_total, _shown + 3));
      widget.onTick();
      if (_shown >= _total) {
        t.cancel();
        widget.onDone();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SelectableText.rich(
      TextSpan(children: _truncateSpans(widget.spans, _shown)),
    );
  }
}

// ===================================================================
// Animasi: pesan muncul & indikator mengetik
// ===================================================================

/// Fade + geser naik sedikit saat pertama kali muncul.
/// Struktur widget selalu sama (animate true/false) supaya state anak
/// (misalnya efek mengetik) tidak ter-reset.
class _FadeSlideIn extends StatefulWidget {
  final bool animate;
  final VoidCallback? onDone;
  final Widget child;

  const _FadeSlideIn({
    super.key,
    required this.animate,
    required this.child,
    this.onDone,
  });

  @override
  State<_FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<_FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: widget.animate ? 0 : 1,
    );
    _curve = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    if (widget.animate) {
      _c.forward().whenComplete(() => widget.onDone?.call());
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _curve.value) * 12),
          child: child,
        ),
      ),
    );
  }
}

/// Tiga titik yang melompat bergantian.
class _TypingDots extends StatefulWidget {
  final Color color;
  const _TypingDots({required this.color});

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = (_c.value + 1 - i * 0.18) % 1.0;
            final bump = t < 0.5 ? math.sin(t / 0.5 * math.pi) : 0.0;
            return Padding(
              padding: EdgeInsets.only(right: i == 2 ? 0 : 5),
              child: Transform.translate(
                offset: Offset(0, -4 * bump),
                child: Opacity(
                  opacity: 0.35 + 0.65 * bump,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: widget.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

// ===================================================================
// Kamera untuk Web (getUserMedia lewat package camera)
// ===================================================================

/// Dialog kamera. Mengembalikan bytes JPEG saat user menekan tombol ambil foto,
/// atau null jika dibatalkan / gagal.
class _WebCameraDialog extends StatefulWidget {
  const _WebCameraDialog();

  @override
  State<_WebCameraDialog> createState() => _WebCameraDialogState();
}

class _WebCameraDialogState extends State<_WebCameraDialog> {
  static const Color _primary = Color(0xff2DB7F5);

  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _index = 0;
  String? _error;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  String _errorText(CameraException e) {
    switch (e.code) {
      case 'CameraAccessDenied':
      case 'CameraAccessDeniedWithoutPrompt':
      case 'CameraAccessRestricted':
        return "Izin kamera ditolak. Klik ikon gembok di address bar browser, "
            "izinkan Kamera, lalu coba lagi.";
      case 'cameraNotFound':
      case 'CameraNotFound':
        return "Kamera tidak ditemukan di perangkat ini.";
      case 'cameraNotReadable':
      case 'CameraNotReadable':
        return "Kamera sedang dipakai aplikasi lain.";
      default:
        return "Gagal membuka kamera (${e.code}).";
    }
  }

  Future<void> _init() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (mounted) setState(() => _error = "Kamera tidak ditemukan.");
        return;
      }
      final front = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      _index = front >= 0 ? front : 0;
      await _start();
    } on CameraException catch (e) {
      if (mounted) setState(() => _error = _errorText(e));
    } catch (e) {
      debugPrint('camera init: $e');
      if (mounted) setState(() => _error = "Gagal membuka kamera.");
    }
  }

  Future<void> _start() async {
    final old = _controller;
    if (mounted) setState(() => _controller = null);
    await old?.dispose();

    final c = CameraController(
      _cameras[_index],
      ResolutionPreset.medium, // cukup tajam, ukuran file tetap kecil
      enableAudio: false,
    );
    try {
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _controller = c);
    } on CameraException catch (e) {
      await c.dispose();
      if (mounted) setState(() => _error = _errorText(e));
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _capturing) return;
    _index = (_index + 1) % _cameras.length;
    await _start();
  }

  Future<void> _capture() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized || _capturing) return;
    setState(() => _capturing = true);
    try {
      final file = await c.takePicture();
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      Navigator.pop(context, bytes);
    } catch (e) {
      debugPrint('capture: $e');
      if (mounted) {
        setState(() {
          _capturing = false;
          _error = "Gagal mengambil foto. Coba lagi.";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;

    Widget body;
    if (_error != null) {
      body = Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.videocam_off_outlined,
              color: Colors.redAccent,
              size: 36,
            ),
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    } else if (c == null || !c.value.isInitialized) {
      body = const SizedBox(
        height: 240,
        child: Center(child: CircularProgressIndicator(color: _primary)),
      );
    } else {
      // Catatan: camera_web sudah otomatis me-mirror preview kamera depan,
      // jadi jangan di-mirror lagi di sini (nanti terbalik dua kali).
      body = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: c.value.aspectRatio,
          child: CameraPreview(c),
        ),
      );
    }

    final ready = _error == null && c != null && c.value.isInitialized;

    return Dialog(
      backgroundColor: const Color(0xff171717),
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Ambil foto",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              body,
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Batal"),
                  ),
                  if (ready)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: _primary),
                      onPressed: _capturing ? null : _capture,
                      icon: const Icon(Icons.photo_camera, size: 18),
                      label: const Text("Ambil"),
                    ),
                  IconButton(
                    tooltip: "Ganti kamera",
                    onPressed: (ready && _cameras.length > 1)
                        ? _switchCamera
                        : null,
                    icon: const Icon(Icons.cameraswitch_outlined),
                    color: Colors.white70,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===================================================================
// Halaman
// ===================================================================

class AiChatPage extends StatefulWidget {
  /// Dipanggil saat user menekan "Booking sekarang".
  /// Jika null, halaman ini ditutup dengan Navigator.pop(context, AiSuggestion).
  final void Function(AiSuggestion suggestion)? onBook;

  const AiChatPage({super.key, this.onBook});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final supabase = Supabase.instance.client;
  final Color primary = const Color(0xff2DB7F5);

  final controller = TextEditingController();
  final scrollController = ScrollController();
  final ImagePicker picker = ImagePicker();

  // Lebar maksimal area konten (agar rapi di web / tablet)
  static const double contentMaxWidth = 760;

  // Lebar maksimal bubble & kartu, dihitung dari lebar konten (bukan lebar layar)
  double get bubbleMax {
    final w = math.min(MediaQuery.sizeOf(context).width, contentMaxWidth);
    return (w - 32) * 0.85; // 32 = padding kiri-kanan list
  }

  // ---------------------------------------------------------------
  // PENGATURAN AVATAR ASISTEN (ubah di sini)
  // ---------------------------------------------------------------
  // Isi dengan path gambar (logo/foto maskot) untuk memakai gambar,
  // contoh: 'assets/images/hayvan_logo.png'. Biarkan null untuk memakai ikon.
  static const String? assistantAvatarAsset = 'assets/images/hayvan_logo.png';

  // Ikon yang dipakai jika gambar tidak diisi. Alternatif lain:
  // Icons.content_cut_rounded, Icons.face_retouching_natural,
  // Icons.smart_toy_outlined, Icons.chat_bubble_outline_rounded
  static const IconData assistantAvatarIcon = Icons.auto_awesome;

  static const double avatarSize = 28;

  // Bubble asisten lebih sempit karena ada avatar + jarak (8) di kirinya
  double get assistantMax => bubbleMax - (avatarSize + 8);

  // Tombol "ke bawah" muncul saat user scroll jauh dari dasar
  final ValueNotifier<bool> showScrollDown = ValueNotifier<bool>(false);

  static const String greetingText =
      "Halo! Aku Asisten Hayvan. Tanya soal layanan, harga, jadwal kosong, "
      "tukang cukur, atau minta saran gaya rambut. Kamu juga bisa kirim foto "
      "untuk dicarikan gaya rambut yang cocok.";

  final List<_ChatMessage> messages = [_ChatMessage('model', greetingText)];

  bool isSending = false;
  bool photoConsentGiven = false;
  int? quotaRemaining;

  // Foto yang sudah dipilih tapi belum dikirim
  Uint8List? pendingImage;
  String? pendingMime;

  static const List<String> suggestions = [
    "Layanan apa saja yang ada?",
    "Siapa yang jago Curly Perm?",
    "Aku wajah bulat, cocok gaya rambut apa?",
    "Ada jadwal kosong hari ini?",
  ];

  @override
  void initState() {
    super.initState();
    scrollController.addListener(onScroll);
    loadHistory();
    loadQuota();
  }

  @override
  void dispose() {
    scrollController.removeListener(onScroll);
    showScrollDown.dispose();
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void onScroll() {
    if (!scrollController.hasClients) return;
    final p = scrollController.position;
    final away = p.maxScrollExtent - p.pixels > 200;
    if (showScrollDown.value != away) showScrollDown.value = away;
  }

  // ---------------------------------------------------------------
  // Utilitas
  // ---------------------------------------------------------------

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  // Dipakai saat efek mengetik: ikuti teks hanya jika user ada di dasar
  void followScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      final p = scrollController.position;
      if (p.maxScrollExtent - p.pixels < 140) {
        scrollController.jumpTo(p.maxScrollExtent);
      }
    });
  }

  void showSnack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
    );
  }

  String mimeFromName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  String rupiah(num v) {
    final s = v.round().toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return 'Rp $b';
  }

  // Riwayat percakapan sebelum pesan ke-[endExclusive]
  // (tanpa sapaan awal dan tanpa pesan error)
  List<Map<String, String>> buildHistory(int endExclusive) {
    if (endExclusive <= 1) return [];
    return messages
        .sublist(1, endExclusive)
        .where((m) => !m.isError)
        .map((m) => {'role': m.role, 'text': m.text})
        .toList();
  }

  // Ubah **tebal** dan "- " menjadi tampilan rapi
  List<InlineSpan> formatSpans(String text, TextStyle base) {
    final cleaned = text.replaceAllMapped(
      RegExp(r'^\s*-\s+', multiLine: true),
      (_) => '•  ',
    );
    final spans = <InlineSpan>[];
    final re = RegExp(r'\*\*(.+?)\*\*');
    var last = 0;
    for (final m in re.allMatches(cleaned)) {
      if (m.start > last) {
        spans.add(
          TextSpan(text: cleaned.substring(last, m.start), style: base),
        );
      }
      spans.add(
        TextSpan(
          text: m.group(1),
          style: base.copyWith(fontWeight: FontWeight.w600, color: primary),
        ),
      );
      last = m.end;
    }
    if (last < cleaned.length) {
      spans.add(TextSpan(text: cleaned.substring(last), style: base));
    }
    return spans;
  }

  // Teks polos untuk tombol Salin
  String plainText(String text) => text
      .replaceAll('**', '')
      .replaceAll(RegExp(r'^\s*-\s+', multiLine: true), '• ');

  // ---------------------------------------------------------------
  // Riwayat tersimpan (teks saja, foto tidak disimpan)
  // ---------------------------------------------------------------

  Future<void> loadHistory() async {
    try {
      final rows = await supabase
          .from('ai_chat_messages')
          .select()
          .order('id', ascending: false)
          .limit(40);

      final loaded = (rows as List).reversed.map<_ChatMessage>((r) {
        final meta = r['meta'] is Map
            ? Map<String, dynamic>.from(r['meta'])
            : null;
        AiSuggestion? sug;
        if (meta?['suggestion'] is Map) {
          sug = AiSuggestion.fromJson(
            Map<String, dynamic>.from(meta!['suggestion']),
          );
          if (sug.isEmpty) sug = null;
        }
        final qr = meta?['quick_replies'] is List
            ? (meta!['quick_replies'] as List).map((e) => e.toString()).toList()
            : <String>[];

        return _ChatMessage(
          r['role'].toString(),
          r['text'].toString(),
          hadImage: r['had_image'] == true,
          suggestion: sug,
          quickReplies: qr,
          dbId: r['id'] as int?,
        );
      }).toList();

      if (!mounted || loaded.isEmpty) return;
      setState(() {
        messages.removeRange(1, messages.length);
        messages.addAll(loaded);
      });
      scrollToBottom();
    } catch (e) {
      debugPrint('loadHistory: $e');
    }
  }

  Future<void> persist(_ChatMessage m) async {
    try {
      final row = await supabase
          .from('ai_chat_messages')
          .insert({
            'role': m.role,
            'text': m.text,
            'had_image': m.image != null || m.hadImage,
            if (m.role == 'model')
              'meta': {
                'suggestion': m.suggestion?.toJson(),
                'quick_replies': m.quickReplies,
              },
          })
          .select('id')
          .single();
      m.dbId = row['id'] as int?;
    } catch (e) {
      debugPrint('persist: $e');
    }
  }

  Future<void> deleteFromDb(Iterable<_ChatMessage> list) async {
    for (final m in list) {
      final id = m.dbId;
      if (id == null) continue;
      try {
        await supabase.from('ai_chat_messages').delete().eq('id', id);
      } catch (e) {
        debugPrint('deleteFromDb: $e');
      }
    }
  }

  Future<void> clearHistory() async {
    if (isSending) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xff171717),
        title: Text(
          "Hapus riwayat chat?",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        content: Text(
          "Seluruh percakapan dengan asisten akan dihapus dan tidak bisa dikembalikan.",
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 12,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    try {
      final uid = supabase.auth.currentUser?.id;
      if (uid != null) {
        await supabase.from('ai_chat_messages').delete().eq('user_id', uid);
      }
      if (!mounted) return;
      setState(() {
        messages
          ..clear()
          ..add(_ChatMessage('model', greetingText));
        pendingImage = null;
        pendingMime = null;
      });
      showSnack("Riwayat dihapus");
    } catch (e) {
      debugPrint('clearHistory: $e');
      showSnack("Gagal menghapus riwayat.");
    }
  }

  // ---------------------------------------------------------------
  // Kuota
  // ---------------------------------------------------------------

  Future<void> loadQuota() async {
    try {
      final r = await supabase.rpc('ai_quota_remaining');
      if (!mounted) return;
      if (r is num) setState(() => quotaRemaining = r.toInt());
    } catch (e) {
      debugPrint('loadQuota: $e');
    }
  }

  // ---------------------------------------------------------------
  // Salin dan feedback
  // ---------------------------------------------------------------

  Future<void> copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    showSnack("Teks disalin");
  }

  Future<void> rate(_ChatMessage m, int index, int rating) async {
    if (m.rating != 0) return;
    setState(() => m.rating = rating);

    var question = '';
    for (var i = index - 1; i >= 0; i--) {
      if (messages[i].role == 'user') {
        question = messages[i].text;
        break;
      }
    }

    try {
      await supabase.from('ai_feedback').insert({
        'question': question,
        'reply': m.text,
        'rating': rating,
      });
      showSnack("Terima kasih atas masukanmu");
    } catch (e) {
      debugPrint('rate: $e');
      if (mounted) setState(() => m.rating = 0);
      showSnack("Gagal mengirim masukan.");
    }
  }

  // ---------------------------------------------------------------
  // Booking
  // ---------------------------------------------------------------

  void openBooking(AiSuggestion s) {
    if (widget.onBook != null) {
      widget.onBook!(s);
    } else {
      Navigator.pop(context, s);
    }
  }

  // ---------------------------------------------------------------
  // Foto
  // ---------------------------------------------------------------

  Future<bool> askPhotoConsent() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xff171717),
          title: Text(
            "Kirim foto ke AI?",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          content: Text(
            "Foto akan dikirim ke Google Gemini untuk dianalisis (bentuk "
            "wajah dan rambut). Aplikasi ini tidak menyimpan fotomu, hanya "
            "teks percakapan. Pada layanan gratis Google, data bisa dipakai "
            "untuk meningkatkan produk mereka, jadi hindari mengirim foto "
            "yang sangat pribadi.",
            style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: primary),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                "Setuju",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
    return ok == true;
  }

  Future<ImageSource?> chooseSource() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xff111111),
      constraints: const BoxConstraints(maxWidth: contentMaxWidth),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.photo_library_outlined, color: primary),
                title: Text(
                  "Pilih dari galeri",
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                ),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
              ListTile(
                leading: Icon(Icons.photo_camera_outlined, color: primary),
                title: Text(
                  "Ambil foto",
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                ),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> attachPhoto() async {
    if (isSending) return;

    if (!photoConsentGiven) {
      final ok = await askPhotoConsent();
      if (!ok || !mounted) return;
      photoConsentGiven = true;
    }

    final source = await chooseSource();
    if (source == null || !mounted) return;

    try {
      Uint8List bytes;
      String mime;

      if (kIsWeb && source == ImageSource.camera) {
        // Di web, image_picker tidak bisa membuka kamera. Pakai dialog kamera sendiri.
        final shot = await showDialog<Uint8List>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const _WebCameraDialog(),
        );
        if (shot == null || !mounted) return;
        bytes = shot;
        mime = 'image/jpeg';
      } else {
        final picked = await picker.pickImage(
          source: source,
          maxWidth: 1024,
          imageQuality: 70,
        );
        if (picked == null) return;
        bytes = await picked.readAsBytes();
        mime = mimeFromName(picked.name);
      }

      if (bytes.length > 4 * 1024 * 1024) {
        showSnack("Foto terlalu besar. Maksimal 4 MB.");
        return;
      }

      if (!mounted) return;
      setState(() {
        pendingImage = bytes;
        pendingMime = mime;
      });
    } catch (e) {
      debugPrint(e.toString());
      showSnack("Gagal mengambil foto.");
    }
  }

  // ---------------------------------------------------------------
  // Kirim, ulangi
  // ---------------------------------------------------------------

  Future<void> send(String raw) async {
    var text = raw.trim();
    final image = pendingImage;
    final mime = pendingMime;

    if ((text.isEmpty && image == null) || isSending) return;

    if (text.isEmpty) {
      text =
          "Please recommend a suitable hairstyle from this photo. "
          "(Tolong beri rekomendasi gaya rambut yang cocok dari foto ini.)";
    }

    final userMsg = _ChatMessage(
      'user',
      text,
      image: image,
      imageMime: mime,
      animateIn: true,
    );

    setState(() {
      messages.add(userMsg);
      pendingImage = null;
      pendingMime = null;
    });
    controller.clear();

    persist(userMsg);
    await requestReply(userMsg, messages.length - 1);
  }

  // Ulangi jawaban terakhir: kirim ulang pertanyaan user terakhir
  Future<void> regenerate() async {
    if (isSending) return;

    final userIndex = messages.lastIndexWhere((m) => m.role == 'user');
    if (userIndex == -1) return;

    final userMsg = messages[userIndex];
    final removed = messages.sublist(userIndex + 1);

    setState(() {
      messages.removeRange(userIndex + 1, messages.length);
    });
    deleteFromDb(removed);

    await requestReply(userMsg, userIndex);
  }

  void addModelMessage(
    String text, {
    bool isError = false,
    AiSuggestion? suggestion,
    List<String> quickReplies = const [],
  }) {
    if (!mounted) return;
    final m = _ChatMessage(
      'model',
      text,
      isError: isError,
      suggestion: suggestion,
      quickReplies: quickReplies,
      shouldAnimate: !isError,
      animateIn: true,
    );
    setState(() => messages.add(m));
    if (!isError) persist(m);
  }

  Future<void> requestReply(_ChatMessage userMsg, int userIndex) async {
    final history = buildHistory(userIndex);

    setState(() => isSending = true);
    scrollToBottom();

    try {
      final body = <String, dynamic>{
        'message': userMsg.text,
        'history': history,
      };

      if (userMsg.image != null) {
        body['image'] = {
          'mime_type': userMsg.imageMime ?? 'image/jpeg',
          'data': base64Encode(userMsg.image!),
        };
      } else {
        // Pertanyaan lanjutan: sertakan foto terakhir dari percakapan
        for (var i = userIndex - 1; i >= 1; i--) {
          final prev = messages[i];
          if (prev.role == 'user' && prev.image != null) {
            body['context_image'] = {
              'mime_type': prev.imageMime ?? 'image/jpeg',
              'data': base64Encode(prev.image!),
            };
            break;
          }
        }
      }

      final res = await supabase.functions.invoke('ai-chat', body: body);

      final data = res.data;
      if (data is Map) {
        final reply = data['reply']?.toString();

        AiSuggestion? sug;
        if (data['suggestion'] is Map) {
          sug = AiSuggestion.fromJson(
            Map<String, dynamic>.from(data['suggestion']),
          );
          if (sug.isEmpty) sug = null;
        }

        final qr = data['quick_replies'] is List
            ? (data['quick_replies'] as List).map((e) => e.toString()).toList()
            : <String>[];

        if (data['quota_remaining'] is num && mounted) {
          setState(
            () => quotaRemaining = (data['quota_remaining'] as num).toInt(),
          );
        }

        addModelMessage(
          reply ?? "Maaf, jawaban tidak terbaca. Coba lagi ya.",
          isError: reply == null,
          suggestion: sug,
          quickReplies: qr,
        );
      } else {
        addModelMessage(
          "Maaf, jawaban tidak terbaca. Coba lagi ya.",
          isError: true,
        );
      }
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map && details['error'] == 'quota_exceeded' && mounted) {
        setState(() => quotaRemaining = 0);
      }
      final msg = details is Map && details['message'] != null
          ? details['message'].toString()
          : "Asisten sedang bermasalah (kode ${e.status}). Coba lagi nanti.";
      addModelMessage(msg, isError: true);
      // Kuota dikembalikan server saat error, sinkronkan tampilan
      if (!(details is Map && details['error'] == 'quota_exceeded')) {
        loadQuota();
      }
    } catch (e) {
      debugPrint(e.toString());
      addModelMessage(
        "Gagal terhubung ke asisten. Periksa koneksi internet lalu coba lagi.",
        isError: true,
      );
    } finally {
      if (mounted) setState(() => isSending = false);
      scrollToBottom();
    }
  }

  // ---------------------------------------------------------------
  // Tampilan
  // ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xff0D0D0D),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleSpacing: 0,
        title: Row(
          children: [
            Icon(Icons.auto_awesome, color: primary, size: 20),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Asisten Hayvan",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (quotaRemaining != null)
                  Text(
                    quotaRemaining == 0
                        ? "Kuota hari ini habis"
                        : "Sisa $quotaRemaining pertanyaan hari ini",
                    style: GoogleFonts.poppins(
                      color: quotaRemaining == 0
                          ? Colors.redAccent
                          : Colors.white54,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            color: const Color(0xff171717),
            onSelected: (v) {
              if (v == 'clear') clearHistory();
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Hapus riwayat",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      // Seluruh konten dipusatkan & dibatasi lebarnya (AppBar tetap full width)
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: contentMaxWidth),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    ListView.builder(
                      controller: scrollController,
                      // 24 di bawah: baris aksi pesan terakhir tidak terpotong
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      itemCount: messages.length + (isSending ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length) return typingItem();
                        return messageItem(index);
                      },
                    ),
                    Positioned(
                      right: 16,
                      bottom: 12,
                      child: ValueListenableBuilder<bool>(
                        valueListenable: showScrollDown,
                        builder: (context, show, _) => AnimatedScale(
                          scale: show ? 1 : 0,
                          duration: const Duration(milliseconds: 160),
                          curve: Curves.easeOut,
                          child: IgnorePointer(
                            ignoring: !show,
                            child: FloatingActionButton.small(
                              heroTag: 'ai_chat_scroll_down',
                              tooltip: "Ke pesan terbaru",
                              elevation: 2,
                              backgroundColor: const Color(0xff171717),
                              shape: CircleBorder(
                                side: BorderSide(
                                  color: primary.withOpacity(0.5),
                                ),
                              ),
                              onPressed: scrollToBottom,
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (messages.length == 1 && pendingImage == null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: suggestions.map((s) => quickChip(s)).toList(),
                  ),
                ),

              // Pratinjau foto yang akan dikirim
              if (pendingImage != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => openImage(pendingImage!),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.memory(
                                pendingImage!,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: -8,
                          right: -8,
                          child: GestureDetector(
                            onTap: () => setState(() {
                              pendingImage = null;
                              pendingMime = null;
                            }),
                            child: const CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.redAccent,
                              child: Icon(
                                Icons.close,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 16, 12),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: "Kirim foto",
                        icon: Icon(Icons.image_outlined, color: primary),
                        onPressed: isSending ? null : attachPhoto,
                      ),
                      Expanded(
                        child: TextField(
                          controller: controller,
                          maxLength: 500,
                          minLines: 1,
                          maxLines: 3,
                          textInputAction: TextInputAction.send,
                          onSubmitted: send,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                          decoration: InputDecoration(
                            counterText: "",
                            hintText: pendingImage != null
                                ? "Tambahkan keterangan (opsional)..."
                                : "Tulis pertanyaan...",
                            hintStyle: const TextStyle(color: Colors.white54),
                            filled: true,
                            fillColor: const Color(0xff131313),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.15),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.15),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: primary,
                        child: IconButton(
                          icon: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: isSending
                              ? null
                              : () => send(controller.text),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget quickChip(String s) {
    return ActionChip(
      backgroundColor: const Color(0xff131313),
      side: const BorderSide(color: Colors.white24),
      label: Text(
        s,
        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11),
      ),
      onPressed: isSending ? null : () => send(s),
    );
  }

  // Pratinjau foto layar penuh (bisa di-zoom)
  void openImage(Uint8List bytes) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: EdgeInsets.zero,
        child: SizedBox.expand(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.pop(ctx),
                  child: const SizedBox.expand(),
                ),
              ),
              Center(
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: SafeArea(
                  child: IconButton(
                    tooltip: "Tutup",
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                    ),
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget assistantAvatar({bool error = false}) {
    final color = error ? Colors.redAccent : primary;

    Widget iconFallback() => Icon(
      error ? Icons.error_outline : assistantAvatarIcon,
      size: avatarSize * 0.5,
      color: color,
    );

    final useImage = !error && assistantAvatarAsset != null;

    return Container(
      width: avatarSize,
      height: avatarSize,
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.15),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: useImage
          ? ClipOval(
              child: Image.asset(
                assistantAvatarAsset!,
                width: avatarSize,
                height: avatarSize,
                fit: BoxFit.cover,
                // Jika file tidak ditemukan, otomatis kembali ke ikon
                errorBuilder: (_, __, ___) => Center(child: iconFallback()),
              ),
            )
          : Center(child: iconFallback()),
    );
  }

  // Bubble "sedang mengetik" dengan tiga titik beranimasi
  Widget typingItem() {
    return _FadeSlideIn(
      key: const ValueKey('typing-indicator'),
      animate: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              assistantAvatar(),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xff171717),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: const _TypingDots(color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget messageItem(int index) {
    final m = messages[index];
    final isUser = m.role == 'user';
    final isGreeting = index == 0;
    final isLast = index == messages.length - 1;

    final column = Column(
      crossAxisAlignment: isUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (m.image != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => openImage(m.image!),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(
                    m.image!,
                    width: math.min(220, bubbleMax),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          )
        else if (m.hadImage)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xff171717),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.image_not_supported_outlined,
                    size: 14,
                    color: Colors.white54,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "Foto (tidak disimpan)",
                    style: GoogleFonts.poppins(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        bubble(m, isUser),
        if (m.suggestion != null) suggestionCard(m.suggestion!),
        if (!isGreeting) actionRow(m, index, isUser, isLast),
        if (!isUser &&
            isLast &&
            !isSending &&
            !m.isError &&
            m.quickReplies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: m.quickReplies.map((q) => quickChip(q)).toList(),
            ),
          ),
        const SizedBox(height: 10),
      ],
    );

    return _FadeSlideIn(
      key: ObjectKey(m),
      animate: m.animateIn,
      onDone: () => m.animateIn = false,
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: isUser
            ? column
            : Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  assistantAvatar(error: m.isError),
                  const SizedBox(width: 8),
                  Flexible(child: column),
                ],
              ),
      ),
    );
  }

  Widget suggestionCard(AiSuggestion s) {
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 15, color: primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );

    final maxW = assistantMax;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      constraints: BoxConstraints(
        minWidth: math.min(240, maxW),
        maxWidth: maxW,
      ),
      decoration: BoxDecoration(
        color: const Color(0xff131313),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primary.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Rekomendasi untukmu",
            style: GoogleFonts.poppins(
              color: Colors.white54,
              fontSize: 10,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          if (s.layananNama != null)
            line(Icons.content_cut_rounded, s.layananNama!),
          if (s.harga != null)
            line(
              Icons.payments_outlined,
              s.durasi != null
                  ? "${rupiah(s.harga!)}  •  ${s.durasi!.round()} menit"
                  : rupiah(s.harga!),
            ),
          if (s.tukangNama != null)
            line(Icons.person_outline_rounded, s.tukangNama!),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => openBooking(s),
              icon: const Icon(
                Icons.event_available_rounded,
                size: 16,
                color: Colors.white,
              ),
              label: Text(
                "Booking sekarang",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget actionRow(_ChatMessage m, int index, bool isUser, bool isLast) {
    final canRegenerate = !isUser && isLast && !isSending;
    final canRate = !isUser && !m.isError;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!m.isError)
          actionButton(
            icon: Icons.copy_rounded,
            label: "Salin",
            onTap: () => copyText(plainText(m.text)),
          ),
        if (canRegenerate)
          actionButton(
            icon: Icons.refresh_rounded,
            label: m.isError ? "Coba lagi" : "Ulangi",
            onTap: regenerate,
          ),
        if (canRate) ...[
          iconAction(
            icon: m.rating == 1
                ? Icons.thumb_up_alt
                : Icons.thumb_up_alt_outlined,
            active: m.rating == 1,
            onTap: () => rate(m, index, 1),
          ),
          iconAction(
            icon: m.rating == -1
                ? Icons.thumb_down_alt
                : Icons.thumb_down_alt_outlined,
            active: m.rating == -1,
            onTap: () => rate(m, index, -1),
          ),
        ],
      ],
    );
  }

  Widget iconAction({
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 14, color: active ? primary : Colors.white54),
      ),
    );
  }

  Widget actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: Colors.white54,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, size: 14),
      label: Text(label, style: GoogleFonts.poppins(fontSize: 11)),
    );
  }

  Widget bubble(_ChatMessage m, bool isUser) {
    final baseStyle = GoogleFonts.poppins(
      color: Colors.white,
      fontSize: 13,
      height: 1.5,
    );

    final Widget content;
    if (m.isError) {
      content = SelectableText(m.text, style: baseStyle);
    } else if (isUser) {
      content = SelectableText(m.text, style: baseStyle);
    } else {
      content = _TypewriterText(
        spans: formatSpans(m.text, baseStyle),
        animate: m.shouldAnimate,
        onTick: followScroll,
        onDone: () => m.shouldAnimate = false,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: BoxConstraints(maxWidth: isUser ? bubbleMax : assistantMax),
      decoration: BoxDecoration(
        color: isUser
            ? primary
            : (m.isError
                  ? Colors.red.withOpacity(0.15)
                  : const Color(0xff171717)),
        borderRadius: BorderRadius.circular(16),
        border: isUser
            ? null
            : Border.all(color: m.isError ? Colors.redAccent : Colors.white12),
      ),
      child: content,
    );
  }
}
