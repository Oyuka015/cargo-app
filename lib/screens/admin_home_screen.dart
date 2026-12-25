import 'package:flutter/material.dart';

import '../widgets/logout_button.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Админ'),
        actions: const [LogoutButton()],
      ),
      body: const Center(child: Text('Бүх ачаа энд харагдана')),
    );
  }
}
