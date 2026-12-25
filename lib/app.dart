import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/parcel_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/parcel_provider.dart';
 
class CargoApp extends StatefulWidget {
  const CargoApp({
    super.key,
    required this.auth,
    required this.parcelRepository,
  });

  final AuthProvider auth;
  final ParcelRepository parcelRepository;

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> { 
  late final _router = createRouter(widget.auth);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.auth),
        ChangeNotifierProvider(
          create: (_) => ParcelProvider(widget.parcelRepository),
        ),
      ],
      child: MaterialApp.router(
        title: 'Карго',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: _router,
      ),
    );
  }
}
