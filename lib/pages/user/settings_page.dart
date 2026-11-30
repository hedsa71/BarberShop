import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const Color primary = Color(0xff2DB7F5);
  final supabase = Supabase.instance.client;

  final usernameController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    usernameController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _toast(String message, {bool error = false}) {
    if (!mounted) return;
    final color = error ? Colors.redAccent : primary;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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

  Future<void> loadProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final data = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();

      usernameController.text = data['username'] ?? '';
      phoneController.text = data['no_hp'] ?? '';
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> updateProfile() async {
    FocusScope.of(context).unfocus();

    final username = usernameController.text.trim().toLowerCase();
    final phone = phoneController.text.trim();
    final newPass = passwordController.text.trim();
    final confirm = confirmPasswordController.text.trim();

    // Validasi dulu supaya tidak terjadi update setengah jalan
    if (username.isEmpty) {
      _toast("Username tidak boleh kosong", error: true);
      return;
    }
    if (newPass.isNotEmpty) {
      if (newPass.length < 6) {
        _toast("Password baru minimal 6 karakter", error: true);
        return;
      }
      if (newPass != confirm) {
        _toast("Konfirmasi password baru tidak cocok!", error: true);
        return;
      }
    }

    setState(() => isSaving = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      await supabase
          .from('profiles')
          .update({'username': username, 'no_hp': phone})
          .eq('id', user.id);

      if (newPass.isNotEmpty) {
        await supabase.auth.updateUser(UserAttributes(password: newPass));
      }

      if (!mounted) return;
      _toast("Profil berhasil diperbarui!");
      Navigator.pop(context);
    } catch (e) {
      _toast("Gagal update: $e", error: true);
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xff171717),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.white12),
        ),
        title: Text(
          "Keluar dari akun?",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          "Kamu perlu masuk lagi untuk melakukan booking.",
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              "Batal",
              style: GoogleFonts.poppins(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              "Keluar",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await handleLogout();
  }

  Future<void> handleLogout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, "/", (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final username = usernameController.text.trim();
    final inisial = username.isEmpty ? 'U' : username[0].toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xff0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xff0D0D0D),
        elevation: 0,
        title: Text(
          "PENGATURAN",
          style: GoogleFonts.bebasNeue(
            letterSpacing: 1.5,
            color: Colors.white,
            fontSize: 24,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: primary.withOpacity(0.6),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withOpacity(0.25),
                              blurRadius: 22,
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 38,
                          backgroundColor: primary,
                          child: Text(
                            inisial,
                            style: GoogleFonts.poppins(
                              fontSize: 30,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        username.isEmpty ? "Pengguna" : username,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),

                _sectionTitle("INFORMASI AKUN"),
                _card([
                  inputField(
                    "Username",
                    usernameController,
                    Icons.person_outline,
                  ),
                  const SizedBox(height: 16),
                  inputField(
                    "No HP",
                    phoneController,
                    Icons.phone_android_outlined,
                    keyboard: TextInputType.phone,
                  ),
                ]),
                const SizedBox(height: 22),

                _sectionTitle("GANTI PASSWORD"),
                _card([
                  passwordField(
                    "Password Baru (Opsional)",
                    passwordController,
                    hidePassword,
                    () => setState(() => hidePassword = !hidePassword),
                  ),
                  const SizedBox(height: 16),
                  passwordField(
                    "Konfirmasi Password Baru",
                    confirmPasswordController,
                    hideConfirmPassword,
                    () => setState(
                      () => hideConfirmPassword = !hideConfirmPassword,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Kosongkan jika tidak ingin mengubah password.",
                    style: GoogleFonts.poppins(
                      color: Colors.white38,
                      fontSize: 11,
                    ),
                  ),
                ]),
                const SizedBox(height: 30),

                saveButton(onPressed: updateProfile),
                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: Colors.redAccent.withOpacity(0.7),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _confirmLogout,
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: Colors.redAccent,
                      size: 18,
                    ),
                    label: Text(
                      "KELUAR",
                      style: GoogleFonts.poppins(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        t,
        style: GoogleFonts.poppins(
          color: Colors.white54,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  InputDecoration _decoration(IconData icon, {Widget? suffix}) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c, width: w),
    );
    return InputDecoration(
      prefixIcon: Icon(icon, color: primary, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xff131313),
      contentPadding: const EdgeInsets.symmetric(vertical: 15),
      border: b(Colors.white12),
      enabledBorder: b(Colors.white12),
      focusedBorder: b(primary, 1.5),
    );
  }

  Widget inputField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType? keyboard,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboard,
          cursorColor: primary,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 13.5),
          decoration: _decoration(icon),
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget passwordField(
    String label,
    TextEditingController controller,
    bool hidden,
    VoidCallback onTap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: hidden,
          cursorColor: primary,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 13.5),
          decoration: _decoration(
            Icons.lock_outline,
            suffix: IconButton(
              splashRadius: 20,
              onPressed: onTap,
              icon: Icon(
                hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.white38,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget saveButton({required VoidCallback onPressed}) {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: isSaving ? null : onPressed,
        child: isSaving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                "SIMPAN PERUBAHAN",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }
}
