import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/admin_home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/parcel_detail_screen.dart';
import '../screens/parcel_form_screen.dart';
import '../screens/parcel_list_screen.dart';
import '../screens/register_screen.dart';
import 'route_guard.dart';

GoRouter createRouter(AuthProvider auth) => GoRouter(
      initialLocation: '/login',
      // Нэвтрэх, гарах бүрт redirect дахин ажиллана.
      refreshListenable: auth,
      redirect: (context, state) =>
          redirectFor(user: auth.user, path: state.uri.path),
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/parcels',
          builder: (context, state) => const ParcelListScreen(),
          routes: [
            // 'new' нь ':code'-оос өмнө байх ёстой.
            GoRoute(
              path: 'new',
              builder: (context, state) => const ParcelFormScreen(),
            ),
            GoRoute(
              path: ':code',
              builder: (context, state) => ParcelDetailScreen(
                trackingCode: state.pathParameters['code'] ?? '',
              ),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) => ParcelFormScreen(
                    trackingCode: state.pathParameters['code'],
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminHomeScreen(),
        ),
      ],
    );
