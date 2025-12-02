import 'package:hive_flutter/hive_flutter.dart';
import 'package:assingnment_4/models/activity.dart';

class LocalStorageService {
  static const String boxName = 'activitiesBox';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ActivityAdapter());
    await Hive.openBox<Activity>(boxName);
  }

  static Box<Activity> get box => Hive.box<Activity>(boxName);

  static List<Activity> getRecentFive() {
    final box = Hive.box<Activity>(boxName);
    final all = box.values.toList();
    all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return all.take(5).toList();
  }

  static Future<void> saveRecent(List<Activity> activities) async {
    final box = Hive.box<Activity>(boxName);
    await box.clear();
    for (final a in activities) {
      await box.put(a.id, a);
    }
  }

  static Future<void> addActivity(Activity a) async {
    final box = Hive.box<Activity>(boxName);
    await box.put(a.id, a);
  }

  static Future<void> deleteActivity(String id) async {
    final box = Hive.box<Activity>(boxName);
    await box.delete(id);
  }
}
