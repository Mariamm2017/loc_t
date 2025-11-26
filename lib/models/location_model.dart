import 'package:hive/hive.dart';
part 'location_model.g.dart';

@HiveType(typeId: 1)
class LocationModel {
  @HiveField(0)
  double lat;

  @HiveField(1)
  double lng;

  @HiveField(2)
  DateTime time;

  LocationModel(this.lat, this.lng, this.time);
}
