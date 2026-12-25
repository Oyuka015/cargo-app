import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../core/parcel_rules.dart';
import '../models/parcel_status.dart';
import '../providers/auth_provider.dart';
import '../providers/parcel_provider.dart';

class ParcelDetailScreen extends StatelessWidget {
  const ParcelDetailScreen({super.key, required this.trackingCode});

  final String trackingCode;

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ачаа устгах уу?'),
        content: Text('$trackingCode бүртгэлийг буцааж сэргээхгүй.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Болих'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Устгах'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<ParcelProvider>().delete(trackingCode);
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Ачаа устлаа')));
    if (error == null && context.mounted) context.go('/parcels');
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final parcel = context.watch<ParcelProvider>().findByCode(trackingCode);

    if (user == null || parcel == null) {
      return Scaffold(
        appBar: AppBar(title: Text(trackingCode)),
        body: const Center(child: Text('Ачаа олдсонгүй')),
      );
    }

    final canEdit = ParcelRules.canEditOrDelete(user, parcel);
    return Scaffold(
      appBar: AppBar(
        title: Text(parcel.trackingCode),
        actions: [
          if (canEdit) ...[
            IconButton(
              tooltip: 'Засах',
              icon: const Icon(Icons.edit),
              onPressed: () => context.push('/parcels/$trackingCode/edit'),
            ),
            IconButton(
              tooltip: 'Устгах',
              icon: const Icon(Icons.delete),
              onPressed: () => _delete(context),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Барааны тайлбар'),
            subtitle: Text(parcel.description),
          ),
          ListTile(
            title: const Text('Жин'),
            trailing: Text(parcel.weightGrams?.asKilograms ?? 'Жинлээгүй'),
          ),
          ListTile(
            title: const Text('Үнэ'),
            trailing: Text(parcel.price?.asPrice ?? '—'),
          ),
          const Divider(),
          ListTile(
            title: Text(
              'Төлөвийн түүх',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final status in ParcelStatus.values)
            ListTile(
              leading: Icon(
                parcel.enteredAt(status) == null
                    ? Icons.radio_button_unchecked
                    : Icons.check_circle,
              ),
              title: Text(status.label),
              subtitle: Text(
                parcel.enteredAt(status)?.asDateTime ?? 'Хүлээгдэж байна',
              ),
            ),
        ],
      ),
    );
  }
}
