import 'package:hive_flutter/hive_flutter.dart';
import '../models/location_model.dart';

class HiveManager {
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(LocationModelAdapter());
    await Hive.openBox<LocationModel>('locations');
  }

  static Box<LocationModel> get box => Hive.box<LocationModel>('locations');

  static saveLocation(LocationModel model) {
    box.add(model);
  }

  static List<LocationModel> getAll() {
    return box.values.toList();
  }
}
