import 'dart:async';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:loc_t/models/location_model.dart';

import '../hive/hive_manager.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
Future<void> initializeBackgroundService() async {
  final service = FlutterBackgroundService();

  await service.configure(
      iosConfiguration: IosConfiguration(),
      androidConfiguration: AndroidConfiguration(
          onStart: onStart, autoStart: false, isForegroundMode: true));
}

void onStart(ServiceInstance service) {
  if (service is AndroidServiceInstance) {
    service.setForegroundNotificationInfo(
        title: "Location Service", content: 'Tracking Location in background');
  }
  Timer.periodic(Duration(seconds: 10), (timer) async {
    try {
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best);
      HiveManager.saveLocation(
          LocationModel(pos.latitude, pos.longitude, pos.timestamp));
    } catch (e) {}
  });

  service.on('stopService').listen((event) {
    service.stopSelf();
  });
}
