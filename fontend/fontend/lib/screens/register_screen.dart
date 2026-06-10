import 'package:flutter/material.dart';
import '../services/auth_api_service.dart';
import '../services/social_auth_service.dart';
import 'login_screen.dart';

const _primaryRed = Color(0xFFDB3022);
const _pageBg = Color(0xFFF9F9F9);

class RegisterScreen extends StatefulWidget {
  final bool isFirstScreen;

  const RegisterScreen({super.key, this.isFirstScreen = false});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _api = AuthApiService();
  final _social = SocialAuthService();

  bool _loading = false;
  bool _googleLoading = false;
  bool _facebookLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool success = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _goToLoginAfterMessage() async {
    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showMessage('Vui lòng nhập đầy đủ họ tên, email và mật khẩu');
      return;
    }

    if (!email.contains('@')) {
      _showMessage('Email không hợp lệ');
      return;
    }

    if (password.length < 6) {
      _showMessage('Mật khẩu phải có ít nhất 6 ký tự');
      return;
    }

    setState(() => _loading = true);

    try {
      await _api.register(
        name: name,
        email: email,
        password: password,
      );

      _showMessage(
        'Tài khoản đăng ký thành công. Vui lòng đăng nhập.',
        success: true,
      );

      await _goToLoginAfterMessage();
    } catch (e) {
      _showMessage(_cleanError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _registerWithGoogle() async {
    setState(() => _googleLoading = true);

    try {
      final idToken = await _social.signInWithGoogleAndGetFirebaseIdToken();

      await _api.registerGoogle(idToken);

      await _social.signOut();

      _showMessage(
        'Đăng ký Google thành công. Vui lòng đăng nhập lại.',
        success: true,
      );

      await _goToLoginAfterMessage();
    } catch (e) {
      _showMessage(_cleanError(e));
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  Future<void> _registerWithFacebook() async {
    setState(() => _facebookLoading = true);

    try {
      final idToken = await _social.signInWithFacebookAndGetFirebaseIdToken();

      await _api.registerFacebook(idToken);

      await _social.signOut();

      _showMessage(
        'Đăng ký Facebook thành công. Vui lòng đăng nhập lại.',
        success: true,
      );

      await _goToLoginAfterMessage();
    } catch (e) {
      _showMessage(_cleanError(e));
    } finally {
      if (mounted) setState(() => _facebookLoading = false);
    }
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 78),

                const Text(
                  'Sign up',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 48),

                FigmaInputCard(
                  controller: _nameController,
                  labelText: 'Name',
                  hintText: 'Your name',
                  showCheck: true,
                ),

                const SizedBox(height: 8),

                FigmaInputCard(
                  controller: _emailController,
                  labelText: 'Email',
                  hintText: 'Enter your email',
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 8),

                FigmaInputCard(
                  controller: _passwordController,
                  labelText: 'Password',
                  hintText: 'Password',
                  isPassword: true,
                ),

                const SizedBox(height: 16),

                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: _goToLogin,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Already have an account? Login',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.arrow_right_alt,
                          color: _primaryRed,
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                FigmaMainButton(
                  text: 'SIGN UP',
                  loading: _loading,
                  onPressed: _register,
                ),

                const SizedBox(height: 34),

                const Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: Color(0xFFDADADA),
                        thickness: 1,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'OR',
                        style: TextStyle(
                          color: Color(0xFF777777),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: Color(0xFFDADADA),
                        thickness: 1,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                FigmaOutlineButton(
                  text: 'LOGIN',
                  onPressed: _goToLogin,
                ),

                const SizedBox(height: 88),

                const Center(
                  child: Text(
                    'Or sign up with social account',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SocialTile(
                      imagePath: 'assets/images/google.png',
                      loading: _googleLoading,
                      onTap: _registerWithGoogle,
                    ),
                    const SizedBox(width: 16),
                    SocialTile(
                      imagePath: 'assets/images/facebook.png',
                      loading: _facebookLoading,
                      onTap: _registerWithFacebook,
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FigmaInputCard extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final bool isPassword;
  final bool showCheck;
  final TextInputType keyboardType;

  const FigmaInputCard({
    super.key,
    required this.controller,
    required this.labelText,
    required this.hintText,
    this.isPassword = false,
    this.showCheck = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          labelStyle: const TextStyle(
            color: Color(0xFF9B9B9B),
            fontSize: 11,
          ),
          hintStyle: const TextStyle(
            color: Colors.black,
            fontSize: 14,
          ),
          border: InputBorder.none,
          suffixIcon: showCheck
              ? const Icon(
                  Icons.check,
                  color: Colors.green,
                  size: 20,
                )
              : null,
          suffixIconConstraints: const BoxConstraints(minWidth: 20),
        ),
      ),
    );
  }
}

class FigmaMainButton extends StatelessWidget {
  final String text;
  final bool loading;
  final VoidCallback onPressed;

  const FigmaMainButton({
    super.key,
    required this.text,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: _primaryRed.withOpacity(0.30),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryRed,
          disabledBackgroundColor: _primaryRed.withOpacity(0.65),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 21,
                height: 21,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}

class FigmaOutlineButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const FigmaOutlineButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(
            color: _primaryRed,
            width: 1.4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: _primaryRed,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class SocialTile extends StatelessWidget {
  final String imagePath;
  final VoidCallback onTap;
  final bool loading;

  const SocialTile({
    super.key,
    required this.imagePath,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        width: 92,
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Image.asset(
                imagePath,
                width: 26,
                height: 26,
              ),
      ),
    );
  }
}