import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../core/parcel_filter.dart';
import '../models/parcel_status.dart';
import '../providers/auth_provider.dart';
import '../providers/parcel_provider.dart';
import '../widgets/error_view.dart';
import '../widgets/logout_button.dart';
 
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final _search = TextEditingController();
  ParcelStatus? _status; // null = бүгд

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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
        title: const Text('Бүх ачаа'),
        actions: [
          IconButton(
            tooltip: 'Шинэчлэх',
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
          const LogoutButton(),
        ],
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(ParcelProvider provider) {
    final all = provider.parcels;
    if (provider.error != null) {
      return ErrorView(message: provider.error!, onRetry: _load);
    }
    if (provider.isLoading && all.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (all.isEmpty) {
      return const Center(child: Text('Бүртгэлтэй ачаа алга'));
    }

    final visible = filterParcels(all, query: _search.text, status: _status);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Трак код эсвэл утас',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text('Бүгд (${all.length})'),
                selected: _status == null,
                onSelected: (_) => setState(() => _status = null),
              ),
              for (final status in ParcelStatus.values)
                ChoiceChip(
                  label: Text('${status.label} (${countByStatus(all, status)})'),
                  selected: _status == status,
                  onSelected: (_) => setState(() => _status = status),
                ),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('Тохирох ачаа олдсонгүй'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final parcel = visible[index];
                    return Card(
                      child: ListTile(
                        isThreeLine: true,
                        onTap: () => context.push(
                          '/admin/parcels/${parcel.trackingCode}',
                        ),
                        title: Text(parcel.trackingCode),
                        subtitle: Text(
                          '${parcel.ownerName} · ${parcel.ownerPhone}\n'
                          '${parcel.status.label}',
                        ),
                        trailing: Text(parcel.price?.asPrice ?? 'Жинлээгүй'),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
