// import 'dart:convert';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import '../models/earthquake_model.dart';
//
// class EarthquakeController extends GetxController {
//   // লোডিং স্টেট এবং ডেটা লিস্ট (Reactive)
//   var isLoading = true.obs;
//   var earthquakeList = <EarthquakeModel>[].obs;
//
//   @override
//   void onInit() {
//     fetchEarthquakes();
//     super.onInit();
//   }
//
//   // API থেকে ডেটা আনার ফাংশন
//   void fetchEarthquakes() async {
//     try {
//       isLoading(true);
//       // USGS এর সবশেষ ১ দিনের ভূমিকম্পের API (All earthquakes from the past day)
//       var url = Uri.parse('https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_day.geojson');
//
//       var response = await http.get(url);
//
//       if (response.statusCode == 200) {
//         var jsonData = json.decode(response.body);
//         var features = jsonData['features'] as List;
//
//         earthquakeList.value = features.map((e) => EarthquakeModel.fromJson(e)).toList();
//       } else {
//         Get.snackbar("Error", "Data load failed!");
//       }
//     } catch (e) {
//       Get.snackbar("Error", e.toString());
//     } finally {
//       isLoading(false);
//     }
//   }
// }