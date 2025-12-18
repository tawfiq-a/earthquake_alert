import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart'; // নতুন ইমপোর্ট
import '../services/notification_service.dart';
import '../services/background_task.dart'; // taskName পাওয়ার জন্য এটি ইমপোর্ট করতে হবে

class AlertController extends GetxController {
  var statusText = "Initializing...".obs;
  var lastAlertTime = 0.obs;

  // ১. রেঞ্জ (Reactive variable)
  var alertRadiusKm = 500.0.obs;

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    NotificationService.initialize();
    loadSavedSettings();
    startMonitoring();
  }

  // সেভ করা সেটিংস লোড করা
  void loadSavedSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    double? savedRange = prefs.getDouble('alert_radius');
    if (savedRange != null) {
      alertRadiusKm.value = savedRange;
    }
  }

  // স্লাইডার আপডেট এবং সেভ করা
  void updateRange(double value) async {
    alertRadiusKm.value = value;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('alert_radius', value);

    // রেঞ্জ আপডেট হলে মনিটরিং রিস্টার্ট করা ভালো, যাতে নতুন রেঞ্জ ব্যাকগ্রাউন্ডে সেট হয়
    startMonitoring();
  }

  void startMonitoring() async {
    // ১. পারমিশন চেক
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        statusText.value = "Location Permission Denied!";
        return;
      }
    }

    statusText.value = "Scanning active within ${alertRadiusKm.value.toInt()} km";

    // ২. ফোরগ্রাউন্ড লজিক (অ্যাপ চালু থাকা অবস্থায়)
    _checkEarthquake(); // তাৎক্ষণিক চেক

    _timer?.cancel(); // পুরনো টাইমার থাকলে বন্ধ করুন
    _timer = Timer.periodic(const Duration(minutes: 15), (timer) {
      _checkEarthquake();
    });

    Workmanager().registerPeriodicTask(
      "earthquake_monitor_task",
      taskName,
      frequency: const Duration(minutes: 15),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }
  Future<void> _checkEarthquake() async {
    try {
      Position userPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      var url = Uri.parse('https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/1.0_hour.geojson');
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        var features = data['features'] as List;

        SharedPreferences prefs = await SharedPreferences.getInstance();
        int savedTime = prefs.getInt('last_quake_time') ?? 0;

        for (var feature in features) {
          var props = feature['properties'];
          var geometry = feature['geometry']['coordinates'];

          double quakeLat = (geometry[1] as num).toDouble();
          double quakeLng = (geometry[0] as num).toDouble();
          int quakeTime = props['time'];
          double magnitude = (props['mag'] as num).toDouble();
          String place = props['place'];

          if (quakeTime <= savedTime) continue;

          double distanceInMeters = Geolocator.distanceBetween(
            userPosition.latitude, userPosition.longitude, quakeLat, quakeLng,
          );
          double distanceInKm = distanceInMeters / 1000;

          if (distanceInKm <= alertRadiusKm.value && magnitude >= 3.0) {
            _triggerAlert(place, magnitude, distanceInKm);
            await prefs.setInt('last_quake_time', quakeTime);
            lastAlertTime.value = quakeTime;
            break;
          }
        }

        if (!statusText.value.contains("ALERT")) {
          statusText.value = "Monitoring active within ${alertRadiusKm.value.toInt()} km";
        }
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  void _triggerAlert(String place, double mag, double dist) {
    String msg = "Magnitude: $mag\nDistance: ${dist.toStringAsFixed(2)} km\nLocation: $place";
    statusText.value = "⚠️ ALERT: Earthquake Detected!\n$msg";
    NotificationService.showNotification("Earthquake Warning! 🚨", "Mag $mag detected ${dist.toStringAsFixed(0)}km away!");
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}