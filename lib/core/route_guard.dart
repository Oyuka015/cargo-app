import '../models/app_user.dart';
 
String homePathFor(AppUser user) => user.isAdmin ? '/admin' : '/parcels';

String? redirectFor({required AppUser? user, required String path}) {
  final isAuthPage = path == '/login' || path == '/register';

  if (user == null) return isAuthPage ? null : '/login';

  final home = homePathFor(user);
  if (isAuthPage || path == '/') return home;

  final isAdminPage = path == '/admin' || path.startsWith('/admin/');
  final isCustomerPage = path == '/parcels' || path.startsWith('/parcels/');
  if (isAdminPage && !user.isAdmin) return home;
  if (isCustomerPage && user.isAdmin) return home;
  return null;
}
