import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../controllers/auth_controller.dart';
import '../../core/utils/snack_bar_helper.dart';

class LoginView extends StatefulWidget {
  const LoginView({
    super.key,
    required this.authController,
  });

  final AuthController authController;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegisterMode = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showAppSnackBar(
        context,
        'Vui long nhap day du email va mat khau.',
        isError: true,
      );
      return;
    }

    if (_isRegisterMode && password.length < 6) {
      showAppSnackBar(
        context,
        'Mat khau can toi thieu 6 ky tu.',
        isError: true,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    try {
      if (_isRegisterMode) {
        await widget.authController.register(
          email: email,
          password: password,
        );
      } else {
        await widget.authController.signIn(
          email: email,
          password: password,
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        _mapAuthError(error),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      showAppSnackBar(
        context,
        'Nhap email truoc khi yeu cau dat lai mat khau.',
        isError: true,
      );
      return;
    }

    try {
      await widget.authController.sendPasswordResetEmail(email);
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        'Da gui email dat lai mat khau toi $email.',
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        _mapAuthError(error),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF7C59F),
              Color(0xFFFDF5E6),
              Color(0xFFD2F4EA),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.palette_rounded,
                            size: 30,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _isRegisterMode
                              ? 'Tao tai khoan Art Studio'
                              : 'Dang nhap vao Art Studio',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Phien ban moi da tach theo MVC, bo sung luong nghiep vu ve tranh, luu cloud Firebase va quan ly thu vien tac pham.',
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          onSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText:
                                _isRegisterMode ? 'Mat khau moi' : 'Mat khau',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _isSubmitting ? null : _submit,
                            icon: _isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    _isRegisterMode
                                        ? Icons.person_add_alt_1_rounded
                                        : Icons.login_rounded,
                                  ),
                            label: Text(
                              _isRegisterMode ? 'Dang ky tai khoan' : 'Dang nhap',
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _isSubmitting ? null : _resetPassword,
                            icon: const Icon(Icons.mark_email_unread_outlined),
                            label: const Text('Quen mat khau'),
                          ),
                        ),
                        const Divider(height: 28),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const [
                            _FeatureChip(
                              icon: Icons.cloud_done_rounded,
                              label: 'Dong bo Firebase',
                            ),
                            _FeatureChip(
                              icon: Icons.layers_rounded,
                              label: 'Layer & Cong cu',
                            ),
                            _FeatureChip(
                              icon: Icons.history_rounded,
                              label: 'Draft cuc bo',
                            ),
                            _FeatureChip(
                              icon: Icons.grid_view_rounded,
                              label: 'Gallery CRUD',
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Text(
                              _isRegisterMode
                                  ? 'Da co tai khoan?'
                                  : 'Chua co tai khoan?',
                            ),
                            TextButton(
                              onPressed: _isSubmitting
                                  ? null
                                  : () {
                                      setState(() {
                                        _isRegisterMode = !_isRegisterMode;
                                      });
                                    },
                              child: Text(
                                _isRegisterMode ? 'Dang nhap' : 'Dang ky ngay',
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
          ),
        ),
      ),
    );
  }

  String _mapAuthError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Email khong hop le.';
        case 'user-not-found':
          return 'Khong tim thay tai khoan nay.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Thong tin dang nhap khong chinh xac.';
        case 'email-already-in-use':
          return 'Email nay da ton tai.';
        case 'weak-password':
          return 'Mat khau qua yeu.';
        case 'network-request-failed':
          return 'Khong the ket noi mang.';
      }
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }
}
