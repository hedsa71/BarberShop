import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  static const Color primaryBlue = Color(0xff2DB7F5);
  static const Color _bg = Color(0xff0D0D0D);

  final usernameController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final supabase = Supabase.instance.client;

  bool isLoading = false;
  bool hidePassword = true;
  bool hideConfirm = true;

  void showMessage(String message, Color color) {
    if (!mounted) return;
    final isError = color == Colors.redAccent;
    final c = isError ? Colors.redAccent : primaryBlue;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          backgroundColor: const Color(0xff1b1b1b),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: c.withOpacity(0.5)),
          ),
          content: Row(
            children: [
              Icon(
                isError ? Icons.error_outline : Icons.check_circle_outline,
                color: c,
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

  Future<void> registerUser() async {
    FocusScope.of(context).unfocus();

    final namaDanHp = phoneController.text.trim();
    final username = usernameController.text.trim().toLowerCase();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (namaDanHp.isEmpty ||
        username.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showMessage("Semua field wajib diisi!", Colors.redAccent);
      return;
    }

    if (password != confirmPassword) {
      showMessage(
        "Password dan Konfirmasi Password tidak cocok!",
        Colors.redAccent,
      );
      return;
    }

    if (password.length < 6) {
      showMessage("Password minimal harus 6 karakter!", Colors.redAccent);
      return;
    }

    setState(() => isLoading = true);

    try {
      final emailVirtual = "$username@hayvan.com";

      // 1. Daftarkan akun ke Auth Supabase
      final AuthResponse res = await supabase.auth.signUp(
        email: emailVirtual,
        password: password,
      );

      final user = res.user;

      if (user != null) {
        // 2. Masukkan data ke tabel profiles
        await supabase.from('profiles').insert({
          'id': user.id,
          'username': username,
          'nama': username,
          'no_hp': namaDanHp,
          'role': 'User',
        });

        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          "/register-success",
          (route) => false,
        );
      }
    } on AuthException catch (e) {
      showMessage(e.message, Colors.redAccent);
    } catch (e) {
      showMessage("Terjadi kesalahan: $e", Colors.redAccent);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          Positioned(
            top: -120,
            left: -80,
            right: -80,
            child: Container(
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [primaryBlue.withOpacity(0.2), Colors.transparent],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tombol kembali
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white24),
                            color: Colors.black26,
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                      Row(
                        children: [
                          const Icon(
                            Icons.content_cut,
                            color: primaryBlue,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "HAYVAN BARBER.ID",
                            style: GoogleFonts.poppins(
                              color: primaryBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "DAFTAR AKUN",
                        style: GoogleFonts.bebasNeue(
                          color: Colors.white,
                          fontSize: 44,
                          letterSpacing: 2,
                          height: 1.05,
                        ),
                      ),
                      Text(
                        "Buat akun baru untuk mulai booking barber",
                        style: GoogleFonts.poppins(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 30),

                      _field(
                        controller: usernameController,
                        hint: "Username",
                        icon: Icons.person_outline,
                        action: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _field(
                        controller: phoneController,
                        hint: "Nomor HP",
                        icon: Icons.phone_outlined,
                        keyboard: TextInputType.phone,
                        action: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _field(
                        controller: passwordController,
                        hint: "Password",
                        icon: Icons.lock_outline,
                        obscure: hidePassword,
                        action: TextInputAction.next,
                        suffix: _eye(
                          hidePassword,
                          () => setState(() => hidePassword = !hidePassword),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          "Minimal 6 karakter",
                          style: GoogleFonts.poppins(
                            color: Colors.white38,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _field(
                        controller: confirmPasswordController,
                        hint: "Konfirmasi Password",
                        icon: Icons.lock_reset_rounded,
                        obscure: hideConfirm,
                        action: TextInputAction.done,
                        onSubmit: (_) => isLoading ? null : registerUser(),
                        suffix: _eye(
                          hideConfirm,
                          () => setState(() => hideConfirm = !hideConfirm),
                        ),
                      ),
                      const SizedBox(height: 30),

                      Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: primaryBlue.withOpacity(0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: isLoading ? null : registerUser,
                          child: isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  "DAFTAR SEKARANG",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Sudah punya akun?",
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 5),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text(
                              "MASUK SEKARANG!",
                              style: GoogleFonts.poppins(
                                color: primaryBlue,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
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
          ),
        ],
      ),
    );
  }

  Widget _eye(bool hidden, VoidCallback onTap) {
    return IconButton(
      splashRadius: 20,
      onPressed: onTap,
      icon: Icon(
        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: Colors.white38,
        size: 20,
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboard,
    TextInputAction? action,
    ValueChanged<String>? onSubmit,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      textInputAction: action,
      onSubmitted: onSubmit,
      cursorColor: primaryBlue,
      style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.white38, fontSize: 14),
        prefixIcon: Icon(icon, color: primaryBlue, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xff131313),
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryBlue, width: 1.5),
        ),
      ),
    );
  }
}
