import 'package:flutter/material.dart';
import 'package:workmanager/workmanager.dart'; // ইমপোর্ট
import 'package:get/get.dart';
import 'services/background_task.dart'; // ইমপোর্ট
import 'services/notification_service.dart';
import 'views/monitor_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ১. নোটিফিকেশন ইনিশিয়ালাইজ
  NotificationService.initialize();

  // ২. ওয়ার্ক ম্যানেজার ইনিশিয়ালাইজ
  await Workmanager().initialize(
      callbackDispatcher, // background_task.dart এর ফাংশন
      isInDebugMode: true // টেস্টিং এর সময় true রাখুন, পরে false করবেন
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.red),
      home: MonitorView(),
    );
  }
}