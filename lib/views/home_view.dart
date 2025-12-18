// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import '../controllers/earthquake_controller.dart';
//
// class HomeView extends StatelessWidget {
//   // কন্ট্রোলার ইনিশিলাইজ করা
//   final EarthquakeController controller = Get.put(EarthquakeController());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Earthquake Alerts 🚨"),
//         backgroundColor: Colors.redAccent,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: () => controller.fetchEarthquakes(),
//           )
//         ],
//       ),
//       // Obx দিয়ে আমরা UI আপডেট করব যখন ডেটা পরিবর্তন হবে
//       body: Obx(() {
//         if (controller.isLoading.value) {
//           return const Center(child: CircularProgressIndicator());
//         }
//
//         if (controller.earthquakeList.isEmpty) {
//           return const Center(child: Text("No Data Found"));
//         }
//
//         return ListView.builder(
//           itemCount: controller.earthquakeList.length,
//           itemBuilder: (context, index) {
//             var earthquake = controller.earthquakeList[index];
//
//             // সময় ফরম্যাট করা
//             var date = DateTime.fromMillisecondsSinceEpoch(earthquake.time);
//             var formattedDate = DateFormat('yyyy-MM-dd – hh:mm a').format(date);
//
//             return Card(
//               elevation: 4,
//               margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//               child: ListTile(
//                 leading: CircleAvatar(
//                   backgroundColor: _getMagnitudeColor(earthquake.magnitude),
//                   child: Text(
//                     earthquake.magnitude.toStringAsFixed(1),
//                     style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 title: Text(
//                   earthquake.place,
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 subtitle: Text("Time: $formattedDate"),
//                 trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//                 onTap: () {
//                   Get.snackbar("Details", "More info at: ${earthquake.url}");
//                   // এখানে চাইলে url_launcher ব্যবহার করে লিংকে নিয়ে যাওয়া যাবে
//                 },
//               ),
//             );
//           },
//         );
//       }),
//     );
//   }
//
//   // রিখটার স্কেল অনুযায়ী কালার সেট করার ফাংশন
//   Color _getMagnitudeColor(double mag) {
//     if (mag >= 5.0) return Colors.red;
//     if (mag >= 3.0) return Colors.orange;
//     return Colors.green;
//   }
// }