import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../core/parcel_rules.dart';
import '../core/pricing.dart';
import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../providers/parcel_provider.dart';
import '../widgets/status_timeline.dart';
 
class AdminParcelScreen extends StatefulWidget {
  const AdminParcelScreen({super.key, required this.trackingCode});

  final String trackingCode;

  @override
  State<AdminParcelScreen> createState() => _AdminParcelScreenState();
}

class _AdminParcelScreenState extends State<AdminParcelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weight = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }
 
  Future<void> _run(Future<String?> Function() action, String success) async {
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSaving = true);
    final error = await action();
    messenger.showSnackBar(SnackBar(content: Text(error ?? success)));
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _saveWeight() async {
    if (!_formKey.currentState!.validate()) return;
    final grams = parseWeightToGrams(_weight.text)!; 
    final provider = context.read<ParcelProvider>();
    await _run(
      () => provider.setWeight(widget.trackingCode, grams),
      'Жин бүртгэгдлээ',
    );
  }
 
  String? get _pricePreview {
    if (validateWeight(_weight.text) != null) return null;
    return calculatePrice(parseWeightToGrams(_weight.text)!).asPrice;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final provider = context.watch<ParcelProvider>();
    final parcel = provider.findByCode(widget.trackingCode);

    if (user == null || parcel == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.trackingCode)),
        body: const Center(child: Text('Ачаа олдсонгүй')),
      );
    }

    final next = parcel.status.next;
    return Scaffold(
      appBar: AppBar(title: Text(parcel.trackingCode)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(parcel.ownerName),
            subtitle: Text(parcel.ownerPhone),
          ),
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
          if (ParcelRules.canSetWeight(user, parcel))
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const Key('weight-field'),
                    controller: _weight,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Жин (кг)',
                      helperText: _pricePreview == null
                          ? 'Жишээ: 2.5'
                          : 'Үнэ: $_pricePreview',
                    ),
                    validator: validateWeight,
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _isSaving ? null : _saveWeight,
                    child: const Text('Жин хадгалах'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16), 
          if (next != null)
            FilledButton(
              onPressed: _isSaving
                  ? null
                  : () => _run(
                        () => provider.advance(widget.trackingCode, next),
                        'Төлөв: ${next.label}',
                      ),
              child: Text('«${next.label}» болгох'),
            ),
          const Divider(height: 32),
          StatusTimeline(parcel: parcel),
        ],
      ),
    );
  }
}
