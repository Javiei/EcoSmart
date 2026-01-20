import 'package:ecosmart/firebase_options.dart';
import 'package:ecosmart/screens/auth_wrapper.dart';
import 'package:ecosmart/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Mapbox with public token
  MapboxOptions.setAccessToken(
    "pk.eyJ1IjoiamFzaDE4MDkiLCJhIjoiY21rbXA2dWF4MGk4ZDNqb2k5Mzk5ZGFjcCJ9.RhHlvtAkWKvrd9nN4yddGg",
  );

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const EcoSmartApp());
}

class EcoSmartApp extends StatelessWidget {
  const EcoSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoSmart',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AuthWrapper(),
    );
  }
}
