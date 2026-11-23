import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _ChatMessage {
  final String role; // 'user' atau 'model'
  final String text;
  final bool isError;
  final Uint8List? imageBytes; // foto yang dikirim user (hanya untuk tampilan)

  const _ChatMessage(
    this.role,
    this.text, {
    this.isError = false,
    this.imageBytes,
  });
}

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final supabase = Supabase.instance.client;
  final Color primary = const Color(0xff2DB7F5);

  final controller = TextEditingController();
  final scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  final List<_ChatMessage> messages = [
    const _ChatMessage(
      'model',
      "Halo! Aku Asisten Hayvan. Bisa tanya soal layanan, harga, tukang cukur, "
          "atau minta saran gaya rambut juga bisa. Kamu juga bisa kirim foto "
          "untuk dapat saran gaya atau warna rambut yang cocok untuk kamu.",
    ),
  ];

  bool isSending = false;

  // Foto yang sudah dipilih tapi belum dikirim
  Uint8List? pendingImage;
  String pendingMime = 'image/jpeg';
  bool photoNoticeAccepted = false;

  // Batas ukuran foto (byte). Harus lebih kecil dari batas di Edge Function.
  static const int maxImageBytes = 2800000;
  static const List<String> allowedMimes = [
    'image/jpeg',
    'image/png',
    'image/webp',
  ];
  static const String defaultImagePrompt =
      "Tolong beri saran gaya rambut atau warna rambut dari foto ini.";

  static const List<String> suggestions = [
    "Layanan apa saja yang ada?",
    "Siapa yang jago Curly Perm?",
    "Aku wajah bulat, cocok gaya rambut apa?",
    "Jam buka berapa?",
  ];

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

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

  void addModelMessage(String text, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      messages.add(_ChatMessage('model', text, isError: isError));
    });
  }

  void _showSnack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // ---------------------------------------------------------------------------
  // FOTO
  // ---------------------------------------------------------------------------

  String? _detectMime(XFile x) {
    final m = x.mimeType;
    if (m != null && allowedMimes.contains(m)) return m;

    final name = x.name.toLowerCase();
    if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';
    if (name.endsWith('.png')) return 'image/png';
    if (name.endsWith('.webp')) return 'image/webp';

    // Foto kamera di web kadang tanpa ekstensi, anggap JPEG
    if (!name.contains('.')) return 'image/jpeg';
    return null;
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final x = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (x == null) return;

      final mime = _detectMime(x);
      if (mime == null) {
        _showSnack("Format foto tidak didukung. Gunakan JPG, PNG, atau WebP.");
        return;
      }

      final bytes = await x.readAsBytes();
      if (bytes.length > maxImageBytes) {
        _showSnack("Foto terlalu besar, coba foto lain.");
        return;
      }

      if (!mounted) return;
      setState(() {
        pendingImage = bytes;
        pendingMime = mime;
      });
    } catch (e) {
      debugPrint(e.toString());
      _showSnack("Tidak bisa mengambil foto. Periksa izin kamera atau galeri.");
    }
  }

  Future<void> openPhotoSheet() async {
    if (isSending) return;

    // Pemberitahuan privasi, hanya sekali per sesi halaman
    if (!photoNoticeAccepted) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: const Color(0xff171717),
          title: Text(
            "Kirim foto ke AI?",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          content: Text(
            "Foto akan dikirim ke layanan AI (Google Gemini) untuk dianalisis "
            "dan dipakai memberi saran gaya rambut. Jangan kirim foto yang "
            "tidak ingin dibagikan.",
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Batal"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text("Lanjut"),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      photoNoticeAccepted = true;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xff111111),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.photo_camera_outlined, color: primary),
              title: Text(
                "Ambil foto dengan kamera",
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
              ),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: Icon(Icons.photo_library_outlined, color: primary),
              title: Text(
                "Pilih dari galeri",
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
              ),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (source != null) await pickImage(source);
  }

  // ---------------------------------------------------------------------------
  // KIRIM PESAN
  // ---------------------------------------------------------------------------

  Future<void> send(String raw) async {
    if (isSending) return;

    final imageBytes = pendingImage;
    final imageMime = pendingMime;

    var text = raw.trim();
    if (text.isEmpty && imageBytes == null) return;
    if (text.isEmpty) text = defaultImagePrompt;

    // Riwayat percakapan (tanpa sapaan awal dan tanpa pesan error).
    // Foto lama tidak ikut dikirim ulang, hanya teksnya.
    final history = messages
        .skip(1)
        .where((m) => !m.isError)
        .map((m) => {'role': m.role, 'text': m.text})
        .toList();

    setState(() {
      messages.add(_ChatMessage('user', text, imageBytes: imageBytes));
      pendingImage = null;
      isSending = true;
    });
    controller.clear();
    scrollToBottom();

    try {
      final res = await supabase.functions
          .invoke(
            'ai-chat',
            body: {
              'message': text,
              'history': history,
              if (imageBytes != null)
                'image': {
                  'mime_type': imageMime,
                  'data': base64Encode(imageBytes),
                },
            },
          )
          .timeout(const Duration(seconds: 40));

      final data = res.data;
      final reply = data is Map ? data['reply']?.toString() : null;

      addModelMessage(
        reply ?? "Maaf, jawaban tidak terbaca. Coba lagi ya.",
        isError: reply == null,
      );
    } on TimeoutException {
      addModelMessage(
        "Asisten terlalu lama merespons. Coba lagi ya.",
        isError: true,
      );
    } on FunctionException catch (e) {
      final details = e.details;
      final msg = details is Map && details['message'] != null
          ? details['message'].toString()
          : "Asisten sedang bermasalah (kode ${e.status}). Coba lagi nanti.";
      addModelMessage(msg, isError: true);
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

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xff0D0D0D),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            Icon(Icons.auto_awesome, color: primary, size: 20),
            const SizedBox(width: 8),
            Text(
              "Asisten Hayvan",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) => bubble(messages[index]),
            ),
          ),

          if (messages.length == 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: suggestions
                    .map(
                      (s) => ActionChip(
                        backgroundColor: const Color(0xff131313),
                        side: const BorderSide(color: Colors.white24),
                        label: Text(
                          s,
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                        onPressed: () => send(s),
                      ),
                    )
                    .toList(),
              ),
            ),

          if (isSending)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "Asisten sedang menganallisa...",
                    style: GoogleFonts.poppins(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

          // Pratinjau foto yang akan dikirim
          if (pendingImage != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        pendingImage!,
                        width: 84,
                        height: 84,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: -6,
                      right: -6,
                      child: GestureDetector(
                        onTap: () => setState(() => pendingImage = null),
                        child: const CircleAvatar(
                          radius: 11,
                          backgroundColor: Colors.black87,
                          child: Icon(
                            Icons.close,
                            size: 14,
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
                    icon: Icon(
                      Icons.add_photo_alternate_outlined,
                      color: isSending ? Colors.white24 : primary,
                    ),
                    onPressed: isSending ? null : openPhotoSheet,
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
                        hintText: pendingImage == null
                            ? "Tulis pertanyaan..."
                            : "Tambahkan keterangan (opsional)...",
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
                      onPressed: isSending ? null : () => send(controller.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget bubble(_ChatMessage m) {
    final isUser = m.role == 'user';
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.78;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Column(
          crossAxisAlignment: isUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // FOTO: di luar gelembung, tanpa warna dan tanpa border
            if (m.imageBytes != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  m.imageBytes!,
                  width: 200,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 6),
            ],

            // TEKS: satu-satunya yang punya warna dan border
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser
                    ? primary
                    : (m.isError
                          ? Colors.red.withOpacity(0.15)
                          : const Color(0xff171717)),
                borderRadius: BorderRadius.circular(16),
                border: isUser
                    ? null
                    : Border.all(
                        color: m.isError ? Colors.redAccent : Colors.white12,
                      ),
              ),
              child: Text(
                m.text,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
