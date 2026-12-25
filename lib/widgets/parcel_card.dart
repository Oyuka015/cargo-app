import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/parcel.dart';

class ParcelCard extends StatelessWidget {
  const ParcelCard({super.key, required this.parcel, this.onTap});

  final Parcel parcel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(parcel.trackingCode),
        subtitle: Text(parcel.status.label),
        trailing: Text(
          parcel.price?.asPrice ?? 'Жинлээгүй',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
    );
  }
}
