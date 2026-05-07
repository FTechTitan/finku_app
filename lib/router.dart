import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/transacciones_screen.dart';
import 'screens/dicom_screen.dart';
import 'screens/beneficios_screen.dart';
import 'screens/reclamos_screen.dart';
import 'screens/pensiones_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final session = Supabase.instance.client.auth.currentSession;
    final onLogin = state.matchedLocation == '/login';
    if (session == null && !onLogin) return '/login';
    if (session != null && onLogin) return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/transacciones', builder: (_, __) => const TransaccionesScreen()),
    GoRoute(path: '/dicom', builder: (_, __) => const DicomScreen()),
    GoRoute(path: '/beneficios', builder: (_, __) => const BeneficiosScreen()),
    GoRoute(path: '/reclamos', builder: (_, __) => const ReclamosScreen()),
    GoRoute(path: '/pensiones', builder: (_, __) => const PensionesScreen()),
  ],
);
