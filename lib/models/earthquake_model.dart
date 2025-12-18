// class EarthquakeModel {
//   final String place;
//   final double magnitude;
//   final int time;
//   final String url;
//
//   EarthquakeModel({
//     required this.place,
//     required this.magnitude,
//     required this.time,
//     required this.url,
//   });
//
//   // JSON থেকে ডেটা কনভার্ট করার ফ্যাক্টরি মেথড
//   factory EarthquakeModel.fromJson(Map<String, dynamic> json) {
//     return EarthquakeModel(
//       place: json['properties']['place'] ?? 'Unknown Location',
//       magnitude: (json['properties']['mag'] as num?)?.toDouble() ?? 0.0,
//       time: json['properties']['time'] ?? 0,
//       url: json['properties']['url'] ?? '',
//     );
//   }
// }