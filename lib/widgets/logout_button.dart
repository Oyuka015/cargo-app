import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/parcel_provider.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Гарах',
      icon: const Icon(Icons.logout),
      onPressed: () {
        context.read<ParcelProvider>().clear();
        // Гармагц router-ийн redirect /login руу шилжүүлнэ.
        context.read<AuthProvider>().logout();
      },
    );
  }
}
