import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../providers/auth_provider.dart';
import '../providers/parcel_provider.dart';
import '../widgets/error_view.dart';
import '../widgets/logout_button.dart';
import '../widgets/parcel_card.dart';

/// Хэрэглэгчийн нүүр: нийт төлбөр ба өөрийн ачаанууд.
class ParcelListScreen extends StatefulWidget {
  const ParcelListScreen({super.key});

  @override
  State<ParcelListScreen> createState() => _ParcelListScreenState();
}

class _ParcelListScreenState extends State<ParcelListScreen> {
  @override
  void initState() {
    super.initState();
    // load() нь notifyListeners дууддаг тул build дууссаны дараа эхлүүлнэ.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    await context.read<ParcelProvider>().load(user);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParcelProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Миний ачаа'),
        actions: const [LogoutButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/parcels/new'),
        icon: const Icon(Icons.add),
        label: const Text('Ачаа нэмэх'),
      ),
      body: _buildBody(provider),
    );
  }

  /// Дөрвөн төлөв: ачаалж буй, алдаа, хоосон, өгөгдөлтэй.
  Widget _buildBody(ParcelProvider provider) {
    final parcels = provider.parcels;
    if (provider.error != null) {
      return ErrorView(message: provider.error!, onRetry: _load);
    }
    if (provider.isLoading && parcels.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (parcels.isEmpty) {
      return const Center(child: Text('Ачаа алга. Эхний ачаагаа нэмээрэй'));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          if (provider.isOffline)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Интернэтгүй байна. Хадгалсан мэдээллийг харуулж байна'),
            ),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: ListTile(
              title: const Text('Нийт төлбөр'),
              subtitle: const Text('Олгогдоогүй ачаанууд'),
              trailing: Text(
                provider.totalUnpaid.asPrice,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final parcel in parcels)
            ParcelCard(
              parcel: parcel,
              onTap: () => context.push('/parcels/${parcel.trackingCode}'),
            ),
        ],
      ),
    );
  }
}
