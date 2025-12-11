import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'new_password_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController emailController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _autoSendReset();
  }

  Future<void> _autoSendReset() async {
    final prefs = await SharedPreferences.getInstance();
    final lastEmail = prefs.getString('last_login_email') ?? '';
    if (lastEmail.isEmpty) {
      // No last email: show the manual UI (stop loading)
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    // If we have a last email, populate the field and send the reset email immediately
    emailController.text = lastEmail;
    await _sendResetEmail();
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _sendResetEmail() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      _showErrorSnackBar('Please enter your email address.');
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      // First, check if email exists in profiles table
      // This allows us to show a clear error if email doesn't exist
      try {
        final profileCheck = await Supabase.instance.client
            .from('profiles')
            .select('email')
            .eq('email', email)
            .maybeSingle();
        
        // If profile doesn't exist, check if we can still send reset
        // (user might exist in auth but not have profile yet)
        if (profileCheck == null) {
          debugPrint('Email not found in profiles, checking auth...');
        }
      } catch (checkError) {
        debugPrint('Error checking email: $checkError');
        // Continue anyway - might be RLS issue
      }

      // Try to send reset email
      // For local testing, use a web URL that can be accessed from browser
      // In production, use deep link: 'com.shiftsschedulerapp://reset-password'
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'https://eeawsdeiwyesypgabfgu.supabase.co/auth/v1/callback',
      );
      
      if (!mounted) return;
      
      // Show success message and navigate to new password screen
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Reset link sent! Please check your email and click the link to reset your password.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 5),
        ),
      );
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => NewPasswordScreen(email: email)),
      );
    } catch (e) {
      // Check error message to see if email doesn't exist
      final errorString = e.toString().toLowerCase();
      final errorMessage = e.toString();
      
      debugPrint('Password reset error: $errorMessage');
      
      // Supabase returns different error messages for non-existent emails
      if (errorString.contains('user not found') || 
          errorString.contains('email not found') ||
          errorString.contains('no user found') ||
          errorString.contains('user does not exist') ||
          errorString.contains('for_restricted_email') ||
          errorString.contains('invalid email') ||
          (errorString.contains('invalid') && errorString.contains('email'))) {
        if (mounted) {
          _showErrorSnackBar('❌ This email is not registered. Please sign up first.');
        }
      } else {
        // For other errors, show generic message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Error: ${errorMessage.contains('Failed host lookup') ? 'No internet connection' : 'Could not send reset email. Please try again.'}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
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
                    const Text(
                      'Enter your email address and we\'ll send you instructions to reset your password.',
                      style: TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        labelStyle: const TextStyle(color: Colors.white),
                        filled: true,
                        fillColor: Colors.grey[850],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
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
                          onPressed: _isLoading ? null : _sendResetEmail,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Send Reset Link', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                        ),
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