import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  // Design Colors
  static const Color kPrimaryPurple = Color(0xFF6200EE);
  static const Color kLightBg = Color(0xFFF8F9FF);
  static const Color kTextMain = Color(0xFF1A1A2E);

  Future<void> _signIn() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError("Please fill in all fields");
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      // 1. Supabase Auth Login
      final AuthResponse res = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final user = res.user;

      // 2. லாகின் செய்தவுடன் fav_groups டேபிளில் user_id மற்றும் default group சேமிக்கிறோம்
      if (user != null) {
        await Supabase.instance.client.from('fav_groups').upsert({
          'user_id': user.id,
          'group_name': 'My List', // ஆரம்பத்தில் ஒரு default group பெயர்
        });
      }

      // லாகின் வெற்றி - அடுத்த பக்கத்திற்கு செல்ல (உதாரணத்திற்கு SearchPage)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login Successful"), backgroundColor: Colors.green),
        );
        // Navigator.pushReplacementNamed(context, '/search'); // உங்கள் ரூட் பெயர்
      }

    } on AuthException catch (e) {
      _showError(e.message);
    } catch (e) {
      debugPrint("Login Error Detail: $e"); 
      _showError("An unexpected error occurred. Check your internet.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message), 
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBg,
      appBar: AppBar(
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const CircleAvatar(
              radius: 35,
              backgroundColor: kPrimaryPurple,
              child: Icon(Icons.menu_book_rounded, color: Colors.white, size: 35),
            ),
            const SizedBox(height: 30),
            const Text(
              "Welcome Back",
              style: TextStyle(
                color: kTextMain, 
                fontSize: 32, 
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Sign in to access your business book",
              style: TextStyle(
                color: Colors.black38, 
                fontSize: 16, 
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 50),

            _buildTextField(
              label: "EMAIL ADDRESS",
              controller: _emailController,
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 25),

            _buildTextField(
              label: "PASSWORD",
              controller: _passwordController,
              icon: Icons.lock_outline,
              isPassword: true,
              obscureText: !_isPasswordVisible,
              onSuffixTap: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
            ),
            const SizedBox(height: 15),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {},
                child: const Text(
                  "Forgot Password?", 
                  style: TextStyle(color: kPrimaryPurple, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _signIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 8,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24, width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text(
                        "SIGN IN", 
                        style: TextStyle(letterSpacing: 1.5, fontWeight: FontWeight.w900, fontSize: 16),
                      ),
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account? ", style: TextStyle(color: Colors.black45, fontWeight: FontWeight.w600)),
                GestureDetector(
                  onTap: () {},
                  child: const Text("Sign Up", style: TextStyle(color: kPrimaryPurple, fontWeight: FontWeight.w900)),
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onSuffixTap,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label, 
          style: TextStyle(color: kTextMain.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 8))],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: const TextStyle(color: kTextMain, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: kPrimaryPurple.withOpacity(0.5)),
              suffixIcon: isPassword
                  ? GestureDetector(
                      onTap: onSuffixTap,
                      child: Icon(obscureText ? Icons.visibility_off : Icons.visibility, color: Colors.black26),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
            ),
          ),
        ),
      ],
    );
  }
}