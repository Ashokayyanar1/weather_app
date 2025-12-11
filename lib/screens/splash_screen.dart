import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import 'package:geolocator/geolocator.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final provider = Provider.of<WeatherProvider>(context, listen: false);
    await provider.loadFromCache();
    // Try to fetch location-based weather (best-effort)
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        // skip location
      } else {
        const LocationSettings locationSettings = LocationSettings(
          accuracy: LocationAccuracy.low,
          distanceFilter: 100,
        );
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: locationSettings,
        );
        await provider.loadByLocation(pos.latitude, pos.longitude);
      }
    } catch (e) {
      // ignore
    }

    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cyanGradient),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_queue_rounded,
                size: 100,
                color: Colors.white,
              ),
              const SizedBox(height: 24),
              Text('Weather App', style: AppTheme.titleStyle),
              const SizedBox(height: 48),
              const CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
