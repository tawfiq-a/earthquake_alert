import 'dart:convert';
import 'package:workmanager/workmanager.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

// টাস্কের নাম
const String taskName = "earthquakeCheckTask";

// ১. এটি হলো এন্ট্রি পয়েন্ট (Top Level Function হতে হবে)
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // ব্যাকগ্রাউন্ডে নোটিফিকেশন ইনিশিয়ালাইজ করা
    NotificationService.initialize();

    // মেইন কাজ করা
    await _checkEarthquakeHeadless();

    return Future.value(true);
  });
}

// ২. ব্যাকগ্রাউন্ড লজিক (কন্ট্রোলার ছাড়া কাজ করবে)
Future<void> _checkEarthquakeHeadless() async {
  try {
    // সেভ করা সেটিংস লোড করা
    SharedPreferences prefs = await SharedPreferences.getInstance();
    double savedRange = prefs.getDouble('alert_radius') ?? 500.0;
    int savedTime = prefs.getInt('last_quake_time') ?? 0;

    // বর্তমান লোকেশন নেওয়া (ব্যাকগ্রাউন্ডে)
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    // API কল
    var url = Uri.parse('https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/1.0_hour.geojson');
    var response = await http.get(url);

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      var features = data['features'] as List;

      for (var feature in features) {
        var props = feature['properties'];
        var geometry = feature['geometry']['coordinates'];

        double quakeLat = (geometry[1] as num).toDouble();
        double quakeLng = (geometry[0] as num).toDouble();
        int quakeTime = props['time'];
        double magnitude = (props['mag'] as num).toDouble();
        String place = props['place'];

        if (quakeTime <= savedTime) continue;

        // দূরত্ব মাপা
        double distanceInMeters = Geolocator.distanceBetween(
          position.latitude, position.longitude, quakeLat, quakeLng,
        );
        double distanceInKm = distanceInMeters / 1000;

        // কন্ডিশন চেক
        if (distanceInKm <= savedRange && magnitude >= 3.0) {

          // নোটিফিকেশন দেখানো
          NotificationService.showNotification(
            "Earthquake Warning! 🚨",
            "Mag $magnitude detected ${distanceInKm.toStringAsFixed(0)}km away!",
          );

          // টাইম আপডেট করা
          await prefs.setInt('last_quake_time', quakeTime);
          break;
        }
      }
    }
  } catch (e) {
    print("Background Error: $e");
  }
}