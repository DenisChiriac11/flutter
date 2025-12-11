import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';

class NewPasswordScreen extends StatefulWidget {
  final String email;
  final String? initialToken;

  const NewPasswordScreen({
    required this.email,
    this.initialToken,
    super.key,
  });

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController tokenController = TextEditingController();
  bool _isLoading = false;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _updatePassword() async {
    final newPassword = newPasswordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      _showErrorSnackBar('Please fill in all fields.');
      return;
    }

    if (newPassword != confirmPassword) {
      _showErrorSnackBar('Passwords do not match.');
      return;
    }

    // Password strength validation
    final passwordRegex = RegExp(r'^(?=.*[A-Z])(?=.*\d)[A-Za-z\d]{8,}$');
    if (!passwordRegex.hasMatch(newPassword)) {
      _showErrorSnackBar('Password must be at least 8 characters, contain an uppercase letter and a digit.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // First, check if user is authenticated (from token verification)
      final currentUser = Supabase.instance.client.auth.currentUser;
      
      if (currentUser == null) {
        // User not authenticated, try to verify token first if we have one
        final token = widget.initialToken ?? tokenController.text.trim();
        if (token.isNotEmpty) {
          try {
            await Supabase.instance.client.auth.verifyOTP(
              type: OtpType.recovery,
              token: token,
              email: widget.email,
            );
            debugPrint('✅ Token verified, now updating password');
          } catch (tokenError) {
            debugPrint('Token verification error: $tokenError');
            // Try alternative method - exchange code for session
            try {
              // If token is a code from URL, try to exchange it
              final uri = Uri.tryParse(token);
              if (uri != null && uri.hasQuery) {
                final code = uri.queryParameters['code'] ?? uri.fragment.split('&').firstWhere(
                  (param) => param.startsWith('access_token='),
                  orElse: () => '',
                ).replaceAll('access_token=', '');
                
                if (code.isNotEmpty) {
                  await Supabase.instance.client.auth.exchangeCodeForSession(code);
                  debugPrint('✅ Code exchanged for session');
                }
              }
            } catch (exchangeError) {
              debugPrint('Code exchange error: $exchangeError');
              // Continue anyway - might work if token was already processed
            }
          }
        }
      }

      // Update the password
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Password updated successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
      
      await Future.delayed(const Duration(seconds: 1));
      
      if (!mounted) return;
      
      await Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      debugPrint('Password update error: $e');
      final errorMessage = e.toString();
      
      // Provide more specific error messages
      if (errorMessage.contains('session') || errorMessage.contains('token')) {
        _showErrorSnackBar('❌ Session expired. Please request a new reset link.');
      } else if (errorMessage.contains('password')) {
        _showErrorSnackBar('❌ Password does not meet requirements. Please check and try again.');
      } else {
        _showErrorSnackBar('❌ Error: Unable to update password. Please try again or request a new reset link.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // Set initial token if provided
    if (widget.initialToken != null && widget.initialToken!.isNotEmpty) {
      tokenController.text = widget.initialToken!;
      // Auto-process token after a short delay to ensure UI is ready
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkForPasswordResetToken();
      });
    }
  }

  @override
  void dispose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    tokenController.dispose();
    super.dispose();
  }

  Future<void> _checkForPasswordResetToken() async {
    // Check if we have a token from deep link or manual input
    final token = widget.initialToken ?? tokenController.text.trim();
    if (token.isNotEmpty) {
      await _processPasswordResetToken(token);
    }
  }

  Future<void> _processPasswordResetToken(String token) async {
    try {
      // Verify the OTP token from the reset link
      await Supabase.instance.client.auth.verifyOTP(
        type: OtpType.recovery,
        token: token,
        email: widget.email,
      );
      
      debugPrint('✅ Token verified successfully');
    } catch (e) {
      debugPrint('❌ Error verifying token: $e');
      // Token might already be used or expired, but we can still try to update password
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Set New Password', style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 350,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(128),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Reset Password',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Enter your new password',
                      style: const TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: newPasswordController,
                      decoration: InputDecoration(
                        labelText: 'New Password',
                        labelStyle: const TextStyle(color: Colors.white),
                        filled: true,
                        fillColor: Colors.grey[850],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _passwordVisible ? Icons.visibility : Icons.visibility_off,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            setState(() {
                              _passwordVisible = !_passwordVisible;
                            });
                          },
                        ),
                      ),
                      style: const TextStyle(color: Colors.white),
                      obscureText: !_passwordVisible,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: confirmPasswordController,
                      decoration: InputDecoration(
                        labelText: 'Confirm Password',
                        labelStyle: const TextStyle(color: Colors.white),
                        filled: true,
                        fillColor: Colors.grey[850],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _confirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            setState(() {
                              _confirmPasswordVisible = !_confirmPasswordVisible;
                            });
                          },
                        ),
                      ),
                      style: const TextStyle(color: Colors.white),
                      obscureText: !_confirmPasswordVisible,
                    ),
                    const SizedBox(height: 16),
                    // Manual token input for local testing
                    Text(
                      'For local testing: Copy token from email URL and paste here',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: tokenController,
                      decoration: InputDecoration(
                        labelText: 'Token (optional - from email link)',
                        labelStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: Colors.grey[850],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        hintText: 'Paste full URL or token from email here',
                        hintStyle: TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF10B981), Color(0xFF3B82F6)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: _isLoading ? null : _updatePassword,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Update Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Go Back',
                        style: TextStyle(color: Colors.blue, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}