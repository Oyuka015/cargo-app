import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/app_exception.dart';
import '../core/parcel_rules.dart';
import '../core/pricing.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'app_database.dart';
 
typedef ParcelResult = ({List<Parcel> parcels, bool isOffline});
 
class ParcelRepository {
  ParcelRepository(this._database, this._firestore);

  final AppDatabase _database;
  final FirebaseFirestore _firestore;

  static const Duration _timeout = Duration(seconds: 15);

  CollectionReference<Map<String, dynamic>> get _parcels =>
      _firestore.collection('parcels');
 
  Future<ParcelResult> fetchParcels(AppUser viewer) async {
    try {
      final Query<Map<String, dynamic>> query = viewer.isAdmin
          ? _parcels
          : _parcels.where('ownerId', isEqualTo: viewer.id);
      final snapshot = await query
          .get(const GetOptions(source: Source.server))
          .timeout(_timeout);
      final parcels = [
        for (final doc in snapshot.docs)
          Parcel.fromFirestore(doc.id, doc.data()),
      ];
      await _saveLocal(viewer, parcels);
      return (parcels: await _readLocal(viewer), isOffline: false);
    } on TimeoutException {
      return _offlineResult(viewer);
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable') return _offlineResult(viewer);
      throw AppException(firebaseMessage(e.code));
    }
  }

  Future<void> add(
    AppUser owner, {
    required String trackingCode,
    required String description,
  }) =>
      _runTransaction((transaction) async {
        await _ensureCodeIsFree(transaction, trackingCode);
        final now = DateTime.now();
        final parcel = Parcel(
          trackingCode: trackingCode,
          ownerId: owner.id,
          ownerName: owner.name,
          ownerPhone: owner.phone,
          description: description,
          status: ParcelStatus.registered,
          createdAt: now,
          history: [
            StatusHistory(
              trackingCode: trackingCode,
              status: ParcelStatus.registered,
              changedAt: now,
            ),
          ],
        );
        transaction.set(_parcels.doc(trackingCode), parcel.toFirestore());
      });
 
  Future<void> edit(
    AppUser user, {
    required String oldCode,
    required String newCode,
    required String description,
  }) =>
      _runTransaction((transaction) async {
        final parcel = await _getEditable(transaction, user, oldCode);
        if (newCode == oldCode) {
          transaction.update(
            _parcels.doc(oldCode),
            {'description': description},
          );
          return;
        }
        await _ensureCodeIsFree(transaction, newCode);
        transaction.set(
          _parcels.doc(newCode),
          {...parcel.toFirestore(), 'description': description},
        );
        transaction.delete(_parcels.doc(oldCode));
      });

  Future<void> delete(AppUser user, String trackingCode) =>
      _runTransaction((transaction) async {
        await _getEditable(transaction, user, trackingCode);
        transaction.delete(_parcels.doc(trackingCode));
      });
 
  Future<void> setWeight(AppUser user, String trackingCode, int weightGrams) =>
      _runTransaction((transaction) async {
        final parcel = await _getParcel(transaction, trackingCode);
        if (!ParcelRules.canSetWeight(user, parcel)) {
          throw const AppException(
            'Жинг зөвхөн админ «Агуулахад ирсэн» төлөвт бүртгэнэ',
          );
        }
        transaction.update(_parcels.doc(trackingCode), {
          'weightGrams': weightGrams,
          'price': calculatePrice(weightGrams),
        });
      });
 
  Future<void> advance(
    AppUser user,
    String trackingCode,
    ParcelStatus target,
  ) =>
      _runTransaction((transaction) async {
        final parcel = await _getParcel(transaction, trackingCode);
        final error = ParcelRules.advanceError(user, parcel, target);
        if (error != null) throw AppException(error);
        transaction.update(_parcels.doc(trackingCode), {
          'status': target.name,
          'history.${target.name}': DateTime.now().millisecondsSinceEpoch,
        });
      });

  Future<Parcel> _getParcel(Transaction transaction, String code) async {
    final doc = await transaction.get(_parcels.doc(code));
    final data = doc.data();
    if (data == null) throw const AppException('Ачаа олдсонгүй');
    return Parcel.fromFirestore(code, data);
  }
 
  Future<Parcel> _getEditable(
    Transaction transaction,
    AppUser user,
    String code,
  ) async {
    final parcel = await _getParcel(transaction, code);
    if (!ParcelRules.canEditOrDelete(user, parcel)) {
      throw const AppException(
        'Зөвхөн «Бүртгүүлсэн» төлөвт засах, устгах боломжтой',
      );
    }
    return parcel;
  }

  Future<void> _ensureCodeIsFree(Transaction transaction, String code) async {
    const duplicate = AppException('Энэ трак код бүртгэлтэй байна');
    try {
      final doc = await transaction.get(_parcels.doc(code));
      if (doc.exists) throw duplicate;
    } on FirebaseException catch (e) { 
      if (e.code == 'permission-denied') throw duplicate;
      rethrow;
    }
  }

  Future<void> _runTransaction(
    Future<void> Function(Transaction transaction) action,
  ) async {
    try {
      await _firestore.runTransaction(action, timeout: _timeout);
    } on TimeoutException {
      throw const AppException('Сервер хариу өгсөнгүй. Дахин оролдоно уу');
    } on FirebaseException catch (e) {
      throw AppException(firebaseMessage(e.code));
    }
  }

  Future<ParcelResult> _offlineResult(AppUser viewer) async {
    final parcels = await _readLocal(viewer);
    if (parcels.isEmpty) {
      throw const AppException('Интернэт холболтоо шалгана уу');
    }
    return (parcels: parcels, isOffline: true);
  }
 
  Future<void> _saveLocal(AppUser viewer, List<Parcel> parcels) async {
    final users = {viewer.id: viewer};
    for (final parcel in parcels) {
      users.putIfAbsent(
        parcel.ownerId,
        () => AppUser(
          id: parcel.ownerId,
          name: parcel.ownerName,
          phone: parcel.ownerPhone,
          role: UserRole.customer,
        ),
      );
    }

    final db = await _database.database;
    await db.transaction((txn) async {
      await txn.delete('parcels'); 
      await txn.delete('users');
      for (final user in users.values) {
        await txn.insert('users', user.toMap());
      }
      for (final parcel in parcels) {
        await txn.insert('parcels', parcel.toMap());
        for (final item in parcel.history) {
          await txn.insert('status_history', item.toMap());
        }
      }
    });
  }

  Future<List<Parcel>> _readLocal(AppUser viewer) async {
    final db = await _database.database; 
    final where = viewer.isAdmin ? '' : 'WHERE p.owner_id = ?';
    final args = viewer.isAdmin ? <Object?>[] : <Object?>[viewer.id];
    final rows = await db.rawQuery(
      '''
      SELECT p.*, u.name AS owner_name, u.phone AS owner_phone
      FROM parcels p JOIN users u ON u.id = p.owner_id
      $where
      ORDER BY p.created_at DESC
      ''',
      args,
    );

    final historyByCode = <String, List<StatusHistory>>{};
    for (final row in await db.query('status_history', orderBy: 'changed_at')) {
      final item = StatusHistory.fromMap(row);
      historyByCode.putIfAbsent(item.trackingCode, () => []).add(item);
    }

    return [
      for (final row in rows)
        Parcel.fromMap(
          row,
          history: historyByCode[row['tracking_code']] ?? const [],
        ),
    ];
  }
}
