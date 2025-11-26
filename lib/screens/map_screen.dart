import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../hive/hive_manager.dart';
import '../models/location_model.dart';
import '../services/location_service.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  LatLng? _currentPos;
  final List<LatLng> _polyPoints = [];
  StreamSubscription? _posSub;
  bool _isBackgroundRunning = false;

  @override
  void initState() {
    super.initState();
    _startForegroundTracking();
    _loadStoredLocations();
    _checkService();
  }

  Future<void> _checkService() async {
    final service = FlutterBackgroundService();
    final isRunning = await service.isRunning();
    setState(() => _isBackgroundRunning = isRunning);
  }

  void _startForegroundTracking() async {
    final ok = await LocationService.checkPermission();
    if (!ok) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission denied')));
      }
      return;
    }
    _posSub = LocationService.locationStream().listen((pos) {
      final p = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _currentPos = p;
        _polyPoints.add(p);
      });
      HiveManager.saveLocation(
          LocationModel(pos.latitude, pos.longitude, DateTime.now()));
      _mapController?.animateCamera(CameraUpdate.newLatLng(p));
    });
  }

  void _loadStoredLocations() {
    final box = HiveManager.box;
    for (var loc in box.values) {
      _polyPoints.add(LatLng(loc.lat, loc.lng));
    }
  }

  void _startBackground() async {
    await FlutterBackgroundService().startService();
    setState(() => _isBackgroundRunning = true);
  }

  void _stopBackground() {
    FlutterBackgroundService().invoke('stopService');
    setState(() => _isBackgroundRunning = false);
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Live Location Tracker")),
      body: _currentPos == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
              initialCameraPosition:
                  CameraPosition(target: _currentPos!, zoom: 16),
              polylines: {
                Polyline(
                    polylineId: const PolylineId("route"),
                    width: 5,
                    points: _polyPoints)
              },
              markers: {
                if (_currentPos != null)
                  Marker(markerId: const MarkerId("me"), position: _currentPos!)
              },
              onMapCreated: (c) => _mapController = c,
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(children: [
          Expanded(
            child: ElevatedButton(
                onPressed: _isBackgroundRunning ? null : _startBackground,
                child: const Text("Start Background")),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
                onPressed: _isBackgroundRunning ? _stopBackground : null,
                child: const Text("Stop Background")),
          ),
        ]),
      ),
    );
  }
}
