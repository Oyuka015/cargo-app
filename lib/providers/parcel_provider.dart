import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../core/pricing.dart';
import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';

class ParcelProvider extends ChangeNotifier {
  ParcelProvider(this._repository);

  final ParcelRepository _repository;

  AppUser? _user;
  List<Parcel> _parcels = [];
  bool _isLoading = true;
  bool _isOffline = false;
  String? _error;

  List<Parcel> get parcels => List.unmodifiable(_parcels);
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get error => _error;
  int get totalUnpaid => unpaidTotal(_parcels);

  Parcel? findByCode(String code) =>
      _parcels.where((p) => p.trackingCode == code).firstOrNull;

  Future<void> load(AppUser user) async {
    _user = user;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _repository.fetchParcels(user);
      if (_user?.id != user.id) return;  
      _parcels = result.parcels;
      _isOffline = result.isOffline;
    } on AppException catch (e) {
      if (_user?.id == user.id) _error = e.message;
    } finally {
      if (_user?.id == user.id) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }
 
  void clear() {
    _user = null;
    _parcels = [];
    _isLoading = true;
    _isOffline = false;
    _error = null;
    notifyListeners();
  } 

  Future<String?> add({
    required String trackingCode,
    required String description,
  }) =>
      _change(
        (user) => _repository.add(
          user,
          trackingCode: trackingCode,
          description: description,
        ),
      );

  Future<String?> edit({
    required String oldCode,
    required String newCode,
    required String description,
  }) =>
      _change(
        (user) => _repository.edit(
          user,
          oldCode: oldCode,
          newCode: newCode,
          description: description,
        ),
      );

  Future<String?> delete(String trackingCode) =>
      _change((user) => _repository.delete(user, trackingCode));

  Future<String?> setWeight(String trackingCode, int weightGrams) =>
      _change((user) => _repository.setWeight(user, trackingCode, weightGrams));

  Future<String?> advance(String trackingCode, ParcelStatus target) =>
      _change((user) => _repository.advance(user, trackingCode, target));

  Future<String?> _change(Future<void> Function(AppUser user) action) async {
    final user = _user;
    if (user == null) return 'Дахин нэвтэрнэ үү';
    try {
      await action(user);
    } on AppException catch (e) {
      return e.message;
    }
    await load(user);
    return null;
  }
}
