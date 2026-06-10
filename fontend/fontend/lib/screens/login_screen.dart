import 'package:flutter/material.dart';
import '../models/auth_user.dart';
import '../services/auth_api_service.dart';
import '../services/social_auth_service.dart';
import '../services/token_storage.dart';
import 'main_screen.dart';
import 'register_screen.dart';

const _primaryRed = Color(0xFFDB3022);
const _pageBg = Color(0xFFF9F9F9);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _api = AuthApiService();
  final _social = SocialAuthService();
  final _storage = TokenStorage();

  bool _loading = false;
  bool _googleLoading = false;
  bool _facebookLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _finishLogin(AuthUser user) async {
    await _storage.save(
      token: user.token,
      name: user.name,
      email: user.email,
    );

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  void _showMessage(String message, {bool success = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  bool _isNotRegisteredError(String message) {
    final lower = message.toLowerCase();

    return lower.contains('chưa đăng ký') ||
        lower.contains('chua dang ky') ||
        lower.contains('not registered') ||
        lower.contains('account not found') ||
        lower.contains('tài khoản chưa tồn tại') ||
        lower.contains('tai khoan chua ton tai');
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Vui lòng nhập email và mật khẩu');
      return;
    }

    if (!email.contains('@')) {
      _showMessage('Email không hợp lệ');
      return;
    }

    setState(() => _loading = true);

    try {
      final user = await _api.login(
        email: email,
        password: password,
      );

      await _finishLogin(user);
    } catch (e) {
      _showMessage(_cleanError(e));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loginGoogle() async {
    setState(() => _googleLoading = true);

    try {
      final idToken = await _social.signInWithGoogleAndGetFirebaseIdToken();
      final user = await _api.loginGoogle(idToken);

      await _finishLogin(user);
    } catch (e) {
      final message = _cleanError(e);

      if (_isNotRegisteredError(message)) {
        _showMessage(
          'Tài khoản Google này chưa đăng ký. Vui lòng qua Sign up.',
        );
      } else {
        _showMessage(message);
      }
    } finally {
      if (mounted) {
        setState(() => _googleLoading = false);
      }
    }
  }

  Future<void> _loginFacebook() async {
    setState(() => _facebookLoading = true);

    try {
      final idToken = await _social.signInWithFacebookAndGetFirebaseIdToken();
      final user = await _api.loginFacebook(idToken);

      await _finishLogin(user);
    } catch (e) {
      final message = _cleanError(e);

      if (_isNotRegisteredError(message)) {
        _showMessage(
          'Tài khoản Facebook này chưa đăng ký. Vui lòng qua Sign up.',
        );
      } else {
        _showMessage(message);
      }
    } finally {
      if (mounted) {
        setState(() => _facebookLoading = false);
      }
    }
  }

  void _goToSignUp() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const RegisterScreen(isFirstScreen: true),
      ),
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
                  'Login',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 78),

                FigmaInputCard(
                  controller: _emailController,
                  labelText: 'Email',
                  hintText: 'Enter your email',
                  keyboardType: TextInputType.emailAddress,
                  showCheck: true,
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
                    onTap: _goToSignUp,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Don't have an account?  Sign up",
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
                  text: 'LOGIN',
                  loading: _loading,
                  onPressed: _login,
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
                  text: 'SIGN UP',
                  onPressed: _goToSignUp,
                ),

                const SizedBox(height: 88),

                const Center(
                  child: Text(
                    'Or login with social account',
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
                      onTap: _loginGoogle,
                    ),
                    const SizedBox(width: 16),
                    SocialTile(
                      imagePath: 'assets/images/facebook.png',
                      loading: _facebookLoading,
                      onTap: _loginFacebook,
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