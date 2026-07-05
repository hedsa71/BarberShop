import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final Color primary = const Color(0xff2DB7F5);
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
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> updateProfile() async {
    setState(() => isSaving = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      // Update tabel profiles
      await supabase
          .from('profiles')
          .update({
            'username': usernameController.text.trim().toLowerCase(),
            'no_hp': phoneController.text.trim(),
          })
          .eq('id', user.id);

      // Jika user mengisi kolom password baru, sekalian update auth-nya
      if (passwordController.text.isNotEmpty) {
        if (passwordController.text == confirmPasswordController.text) {
          await supabase.auth.updateUser(
            UserAttributes(password: passwordController.text.trim()),
          );
        } else {
          throw "Konfirmasi password baru tidak cocok!";
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile Berhasil Diperbarui!"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal update: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  // Fungsi Logout Baru sesuai kesepakatan
  Future<void> handleLogout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, "/", (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "PENGATURAN",
          style: GoogleFonts.bebasNeue(letterSpacing: 1.5, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            inputField("Username", usernameController, Icons.person_outline),
            const SizedBox(height: 16),
            inputField("No HP", phoneController, Icons.phone_android_outlined),
            const SizedBox(height: 16),
            passwordField(
              "Password Baru (Opsional)",
              passwordController,
              hidePassword,
              () {
                setState(() => hidePassword = !hidePassword);
              },
            ),
            const SizedBox(height: 16),
            passwordField(
              "Konfirmasi Password Baru",
              confirmPasswordController,
              hideConfirmPassword,
              () {
                setState(() => hideConfirmPassword = !hideConfirmPassword);
              },
            ),
            const SizedBox(height: 40),

            // Tombol Simpan
            isSaving
                ? const CircularProgressIndicator()
                : saveButton(onPressed: updateProfile),

            const SizedBox(height: 16),

            // Poin 1.4: Tombol Keluar/Logout Tambahan
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: handleLogout,
                child: Text(
                  "KELUAR / LOGOUT",
                  style: GoogleFonts.poppins(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget inputField(
    String hint,
    TextEditingController controller,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hint,
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.white54),
            filled: true,
            fillColor: Colors.white.withOpacity(0.06),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget passwordField(
    String hint,
    TextEditingController controller,
    bool hidden,
    VoidCallback onTap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hint,
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: hidden,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.lock_outline, color: Colors.white54),
            suffixIcon: IconButton(
              onPressed: onTap,
              icon: Icon(
                hidden ? Icons.visibility_off : Icons.visibility,
                color: Colors.white54,
              ),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.06),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget saveButton({required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          "SIMPAN CHANGER",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
