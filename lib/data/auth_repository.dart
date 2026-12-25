import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/app_exception.dart';
import '../models/app_user.dart';
import 'app_database.dart';
  
class AuthRepository {
  AuthRepository(this._database, this._auth, this._firestore);

  final AppDatabase _database;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const Duration _timeout = Duration(seconds: 15);
 
  String _emailFor(String phone) => '${phone.trim()}@cargo.app';
 
  Future<AppUser?> restore() async {
    final firebaseUser = await _auth.authStateChanges().first;
    if (firebaseUser == null) return null;
 
    final db = await _database.database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [firebaseUser.uid],
    );
    if (rows.isNotEmpty) return AppUser.fromMap(rows.first);

    return _guard(() => _loadProfile(firebaseUser.uid));
  }

  Future<AppUser> login(String phone, String password) => _guard(() async {
        final credential = await _auth
            .signInWithEmailAndPassword(
              email: _emailFor(phone),
              password: password,
            )
            .timeout(_timeout);
        try {
          return await _loadProfile(credential.user!.uid);
        } catch (_) {
          await _auth.signOut();
          rethrow;
        }
      });

  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) =>
      _guard(() async {
        final credential = await _auth
            .createUserWithEmailAndPassword(
              email: _emailFor(phone),
              password: password,
            )
            .timeout(_timeout);
        final firebaseUser = credential.user!;
        final user = AppUser(
          id: firebaseUser.uid,
          name: name.trim(),
          phone: phone.trim(),
          role: UserRole.customer,  
        );
        try {
          await _firestore
              .collection('users')
              .doc(user.id)
              .set(user.toMap()..remove('id'))
              .timeout(_timeout);
        } catch (_) { 
          await firebaseUser.delete();
          rethrow;
        }
        await _saveLocal(user);
        return user;
      });

  Future<void> logout() async {
    await _auth.signOut();
    final db = await _database.database;
    await db.transaction((txn) async {
      await txn.delete('parcels');
      await txn.delete('users');
    });
  }

  Future<AppUser> _loadProfile(String uid) async {
    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .get(const GetOptions(source: Source.server))
        .timeout(_timeout);
    final data = doc.data();
    if (data == null) {
      throw const AppException('Хэрэглэгчийн мэдээлэл олдсонгүй');
    }
    final user = AppUser.fromMap({...data, 'id': uid});
    await _saveLocal(user);
    return user;
  }

  Future<void> _saveLocal(AppUser user) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      await txn.delete('parcels');
      await txn.delete('users');
      await txn.insert('users', user.toMap());
    });
  }
 
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on TimeoutException {
      throw const AppException('Сервер хариу өгсөнгүй. Дахин оролдоно уу');
    } on FirebaseException catch (e) {
      throw AppException(firebaseMessage(e.code));
    }
  }
}
