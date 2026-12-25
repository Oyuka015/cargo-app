import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/auth_repository.dart';
import 'data/parcel_repository.dart';
import 'firebase_options.dart'; // flutterfire configure үүсгэнэ 
import 'providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final database = AppDatabase();
  final firestore = FirebaseFirestore.instance;
  final auth = AuthProvider(
    AuthRepository(database, FirebaseAuth.instance, firestore),
  );
  await auth.restore();

  runApp(
    CargoApp(
      auth: auth,
      parcelRepository: ParcelRepository(database, firestore),
    ),
  );
}
