import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/parcel_provider.dart';

/// Ачаа нэмэх ([trackingCode] == null) ба засах дэлгэц.
class ParcelFormScreen extends StatefulWidget {
  const ParcelFormScreen({super.key, this.trackingCode});

  final String? trackingCode;

  @override
  State<ParcelFormScreen> createState() => _ParcelFormScreenState();
}

class _ParcelFormScreenState extends State<ParcelFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _description = TextEditingController();
  bool _isSaving = false;
  String? _error;

  bool get _isEditing => widget.trackingCode != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final parcel =
          context.read<ParcelProvider>().findByCode(widget.trackingCode!);
      _code.text = widget.trackingCode!;
      _description.text = parcel?.description ?? '';
    }
  }

  @override
  void dispose() {
    _code.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    final provider = context.read<ParcelProvider>();
    final code = normalizeTrackingCode(_code.text);
    final description = _description.text.trim();
    final error = _isEditing
        ? await provider.edit(
            oldCode: widget.trackingCode!,
            newCode: code,
            description: description,
          )
        : await provider.add(trackingCode: code, description: description);

    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isSaving = false;
        _error = error;
      });
      return;
    }
    // Трак код солигдсон байж болох тул шинэ кодынх нь дэлгэрэнгүй рүү.
    context.go(_isEditing ? '/parcels/$code' : '/parcels');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Ачаа засах' : 'Ачаа нэмэх')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Трак код'),
              validator: validateTrackingCode,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Барааны тайлбар'),
              validator: validateDescription,
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: Text(_isSaving ? 'Хадгалж байна…' : 'Хадгалах'),
            ),
          ],
        ),
      ),
    );
  }
}
