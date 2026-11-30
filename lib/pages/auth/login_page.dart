import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const Color primaryBlue = Color(0xff2DB7F5);
  static const Color _bg = Color(0xff0D0D0D);

  final loginController = TextEditingController();
  final passwordController = TextEditingController();
  final supabase = Supabase.instance.client;

  bool hidePassword = true;
  bool isLoading = false;

  void _toast(String message, {bool error = true}) {
    if (!mounted) return;
    final color = error ? Colors.redAccent : primaryBlue;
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

  Future<void> loginUser() async {
    FocusScope.of(context).unfocus();

    final loginInput = loginController.text.trim();
    final password = passwordController.text.trim();

    if (loginInput.isEmpty || password.isEmpty) {
      _toast("Username dan password wajib diisi");
      return;
    }

    setState(() => isLoading = true);

    try {
      final email = loginInput.contains("@")
          ? loginInput
          : "$loginInput@hayvan.com";

      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) throw Exception("Login gagal");

      final profile = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();
      final role = profile['role'].toString().trim().toLowerCase();

      if (!mounted) return;

      if (role == 'admin' || role == 'super admin') {
        Navigator.pushNamedAndRemoveUntil(
          context,
          "/admin-home",
          (route) => false,
        );
      } else {
        Navigator.pushNamedAndRemoveUntil(context, "/home", (route) => false);
      }
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase().contains('invalid')
          ? "Username atau password salah"
          : e.message;
      _toast(msg);
    } catch (e) {
      _toast("Login gagal: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    loginController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // Cahaya biru lembut di latar
          Positioned(
            top: -120,
            left: -80,
            right: -80,
            child: Container(
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [primaryBlue.withOpacity(0.22), Colors.transparent],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 24,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _brand(),
                            const SizedBox(height: 44),
                            Text(
                              "Selamat datang",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Masuk untuk booking potongan terbaikmu.",
                              style: GoogleFonts.poppins(
                                color: Colors.white54,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 26),
                            _field(
                              controller: loginController,
                              hint: "Username",
                              icon: Icons.person_outline,
                              action: TextInputAction.next,
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: passwordController,
                              hint: "Password",
                              icon: Icons.lock_outline,
                              obscure: hidePassword,
                              action: TextInputAction.done,
                              onSubmit: (_) => isLoading ? null : loginUser(),
                              suffix: IconButton(
                                splashRadius: 20,
                                onPressed: () => setState(
                                  () => hidePassword = !hidePassword,
                                ),
                                icon: Icon(
                                  hidePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: Colors.white38,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),
                            Container(
                              height: 54,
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
                                onPressed: isLoading ? null : loginUser,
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
                                        "MASUK",
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Belum punya akun? ",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white60,
                                    fontSize: 12.5,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () =>
                                      Navigator.pushNamed(context, "/register"),
                                  child: Text(
                                    "BUAT SEKARANG!",
                                    style: GoogleFonts.poppins(
                                      color: primaryBlue,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.5,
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
                _buildFooterInfo(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _brand() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: primaryBlue.withOpacity(0.12),
            border: Border.all(color: primaryBlue.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(color: primaryBlue.withOpacity(0.25), blurRadius: 24),
            ],
          ),
          child: const Icon(Icons.content_cut, color: primaryBlue, size: 34),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "HAYVAN",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                height: 1.1,
              ),
            ),
            Text(
              "BARBER.ID",
              style: GoogleFonts.poppins(
                color: primaryBlue,
                fontSize: 13,
                letterSpacing: 3.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    TextInputAction? action,
    ValueChanged<String>? onSubmit,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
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

  Widget _buildFooterInfo() {
    Widget item(IconData icon, String label, String value) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: primaryBlue, size: 15),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: Colors.white38,
                  fontSize: 8.5,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  color: Colors.white70,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: const BoxDecoration(
        color: Color(0xff141414),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        runSpacing: 10,
        spacing: 20,
        children: [
          item(Icons.location_on, "LOKASI", "Bogor"),
          item(Icons.access_time, "JAM BUKA", "10.00 - 21.00"),
          item(Icons.phone, "HUBUNGI", "08xx-xxxx"),
        ],
      ),
    );
  }
}
