import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/providers/chat_provider.dart';
import 'package:student_tutor_app/providers/registration_provider.dart';
import 'package:student_tutor_app/screens/course/add_course_screen.dart';
import 'package:student_tutor_app/screens/course/my_courses_screen.dart';
import 'package:student_tutor_app/screens/course/my_enrollments_screen.dart';
import 'package:student_tutor_app/screens/course/student_course_list_screen.dart';
import 'package:student_tutor_app/screens/dashboard/dashboard_screen.dart';
import 'package:student_tutor_app/screens/login/login_screen.dart';
import 'package:student_tutor_app/screens/register/registration_screen.dart';
import 'package:student_tutor_app/screens/register/email_otp_screen.dart';
import 'package:student_tutor_app/screens/splash/splash_screen.dart';
import 'package:student_tutor_app/services/api_service.dart';
import 'package:student_tutor_app/services/auth_service.dart';
import 'package:student_tutor_app/utils/theme.dart';
import 'package:student_tutor_app/screens/faq_chat_screen.dart';
import 'package:student_tutor_app/services/authenticated_api_service.dart';
import 'package:student_tutor_app/services/parent_service.dart';
import 'package:student_tutor_app/providers/parent_provider.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase for phone authentication
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // We setup MultiProvider to provide all our services and state managers
    // to the widget tree.
    return MultiProvider(
      providers: [
        // The ApiService is a singleton service for making network requests
        Provider<ApiService>(
          create: (_) => ApiService(),
        ),
        // AuthService depends on ApiService to function
        ProxyProvider<ApiService, AuthService>(
          update: (_, apiService, __) => AuthService(apiService),
        ),
        // AuthProvider manages the user's authentication state
        ChangeNotifierProxyProvider<AuthService, AuthProvider>(
          create: (ctx) => AuthProvider(ctx.read<AuthService>()),
          update: (ctx, authService, previous) => AuthProvider(authService),
        ),
        // RegistrationProvider manages the state of the multi-step registration form
        ChangeNotifierProvider<RegistrationProvider>(
          create: (_) => RegistrationProvider(),
        ),
        // ChatProvider manages chat state and unread count
        ChangeNotifierProvider<ChatProvider>(
          create: (_) => ChatProvider(),
        ),
        
        // Parent feature
        ProxyProvider2<ApiService, AuthProvider, AuthenticatedApiService>(
          update: (_, apiService, authProvider, __) => AuthenticatedApiService(apiService, authProvider),
        ),
        ProxyProvider<AuthenticatedApiService, ParentService>(
          update: (_, api, __) => ParentService(api),
        ),
        ChangeNotifierProxyProvider<ParentService, ParentProvider>(
          create: (ctx) => ParentProvider(ctx.read<ParentService>()),
          update: (ctx, service, previous) => ParentProvider(service),
        ),
      ],
      child: MaterialApp(
        title: 'Student Tutor App',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,

        // We use named routes for clean navigation
        initialRoute: SplashScreen.routeName,
        routes: {
          SplashScreen.routeName: (ctx) => const SplashScreen(),
          LoginScreen.routeName: (ctx) => const LoginScreen(),
          RegistrationScreen.routeName: (ctx) => const RegistrationScreen(),
          DashboardScreen.routeName: (ctx) => const DashboardScreen(),
          AddCourseScreen.routeName: (ctx) => const AddCourseScreen(),
          MyCourseListScreen.routeName: (ctx) => const MyCourseListScreen(),
          StudentCourseListScreen.routeName: (ctx) => const StudentCourseListScreen(),
          MyEnrollmentsScreen.routeName: (ctx) => const MyEnrollmentsScreen(),
          FaqChatScreen.routeName: (ctx) => const FaqChatScreen(),
          // Email OTP verification screen (navigated to with arguments from forms)
          EmailOtpScreen.routeName: (ctx) {
            final args = ModalRoute.of(ctx)?.settings.arguments;
            if (args is Map<String, dynamic> && args.containsKey('email')) {
              return EmailOtpScreen(
                email: args['email'] as String,
              );
            }
            // Fallback if arguments are missing
            return const Scaffold(
              body: Center(child: Text('Missing email OTP arguments')),
            );
          },
        },
        // A fallback for unknown routes
        onUnknownRoute: (settings) {
          return MaterialPageRoute(builder: (ctx) => const LoginScreen());
        },
      ),
    );
  }
}