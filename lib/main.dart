import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'src/core/router/app_router.dart';
import 'src/core/theme/app_theme.dart'; // Impor tema baru
import 'src/features/auth/presentation/providers/auth_provider.dart';
import 'src/features/admin/presentation/providers/student_provider.dart';
import 'src/features/admin/presentation/providers/teacher_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => TeacherProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final appRouter = AppRouter(authProvider);

    return MaterialApp.router(
      title: 'Smart School Management',
      // Terapkan tema baru
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Otomatis mengikuti tema sistem (terang/gelap)

      routerConfig: appRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
