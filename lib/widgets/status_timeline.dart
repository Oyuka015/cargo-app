import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
 
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.parcel});

  final Parcel parcel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
    );
  }
}
