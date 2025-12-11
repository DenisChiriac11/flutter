import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart';
import 'auth/login_screen.dart';
import 'auth/sign_in_screen.dart';
import 'auth/reset_password_screen.dart';
import 'auth/new_password_screen.dart';

// Global function to extend session
Future<void> _extendSession(Session session) async {
  try {
    // Refresh the session - this extends its lifetime
    final refreshedSession = await Supabase.instance.client.auth.refreshSession();
    if (refreshedSession.session != null) {
      debugPrint('✅ Session refreshed - extended lifetime');
    }
  } catch (e) {
    debugPrint('Note: Could not refresh session: $e');
  }
}



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://eeawsdeiwyesypgabfgu.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVlYXdzZGVpd3llc3lwZ2FiZmd1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAyOTgyMjgsImV4cCI6MjA3NTg3NDIyOH0.Y1JGTFo6zxZ9aZX6KFQMObgX7o40rF2xJ4rvo9CfBS4',
  );
  
  // Listen for auth state changes (handles deep links automatically)
  Supabase.instance.client.auth.onAuthStateChange.listen((data) {
    final AuthChangeEvent event = data.event;
    final Session? session = data.session;
    
    debugPrint('Auth state changed: $event');
    if (event == AuthChangeEvent.passwordRecovery && session != null) {
      debugPrint('✅ Password recovery session established');
      // Extend session by refreshing it
      _extendSession(session);
    }
    
    // Also extend session for any active session
    if (session != null) {
      _extendSession(session);
    }
  });
  
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AppLinks _appLinks = AppLinks();
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _handleInitialLink();
    _handleIncomingLinks();
  }

  Future<void> _handleInitialLink() async {
    try {
      final uri = await _appLinks.getInitialLink();
      if (uri != null) {
        _processDeepLink(uri);
      }
    } catch (e) {
      debugPrint('Error getting initial link: $e');
    }
  }

  void _handleIncomingLinks() {
    _appLinks.uriLinkStream.listen((uri) {
      _processDeepLink(uri);
    }, onError: (err) {
      debugPrint('Error handling incoming link: $err');
    });
  }

  void _processDeepLink(Uri uri) {
    debugPrint('Processing deep link: $uri');
    
    // Extract token and email from URL
    String? token;
    String? email;
    
    // Check for token in query parameters
    token = uri.queryParameters['token'] ?? 
            uri.queryParameters['access_token'];
    
    // Check for email in query parameters
    email = uri.queryParameters['email'];
    
    // If token is in the fragment (after #), extract it
    if ((token == null || token.isEmpty) && uri.fragment.isNotEmpty) {
      final fragmentParams = uri.fragment.split('&');
      for (final param in fragmentParams) {
        if (param.contains('token=')) {
          token = param.split('=')[1];
          break;
        } else if (param.contains('access_token=')) {
          token = param.split('=')[1];
          break;
        }
      }
    }
    
    // If token is in the full URL string, try to extract it with regex
    if ((token == null || token.isEmpty) && uri.toString().contains('token=')) {
      final tokenMatch = RegExp(r'token=([^&?#]+)').firstMatch(uri.toString());
      token = tokenMatch?.group(1);
    }
    
    if ((token == null || token.isEmpty) && uri.toString().contains('access_token=')) {
      final tokenMatch = RegExp(r'access_token=([^&?#]+)').firstMatch(uri.toString());
      token = tokenMatch?.group(1);
    }
    
    // If we have a token, navigate to new password screen
    if (token != null && token.isNotEmpty) {
      // Try to get email from current user or use from URL
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (email == null || email.isEmpty) {
        email = currentUser?.email ?? '';
      }
      
      // If still no email, try to extract from URL or use placeholder
      if (email.isEmpty) {
        email = uri.queryParameters['email'] ?? 'user@example.com';
      }
      
      debugPrint('✅ Extracted token from deep link, navigating to password reset');
      
      // Navigate to new password screen
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final navigator = navigatorKey.currentState;
        if (navigator != null) {
          navigator.pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => NewPasswordScreen(
                email: email ?? 'user@example.com',
                initialToken: token,
              ),
            ),
            (route) => false,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Shifts Scheduler',
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/sign_in': (context) => const SignInScreen(),
        '/reset_password': (context) => const ResetPasswordScreen(),
      },
    );
  }
}
