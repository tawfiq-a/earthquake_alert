import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/alert_controller.dart';

class MonitorView extends StatelessWidget {
  final AlertController controller = Get.put(AlertController());

  MonitorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Safety Monitor 🛡️"),
        backgroundColor: Colors.redAccent,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Obx(() => Icon(
                Icons.radar,
                size: 80,
                color: controller.lastAlertTime.value > 0 ? Colors.red : Colors.green,
              )),

              const SizedBox(height: 20),

              const Text(
                "Detection Range Settings",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300)
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Alert Radius:"),

                        Obx(() => Text(
                          "${controller.alertRadiusKm.value.toInt()} km",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue),
                        )),
                      ],
                    ),
                    Obx(() => Slider(
                      value: controller.alertRadiusKm.value,
                      min: 100,
                      max: 3000,
                      divisions: 29,
                      activeColor: Colors.redAccent,
                      label: "${controller.alertRadiusKm.value.toInt()} km",
                      onChanged: (value) {
                        controller.updateRange(value);
                      },
                    )),
                    const Text("Adjust slider to set monitoring distance", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              const Text("System Status:", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),

              Obx(() => Text(
                controller.statusText.value,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: controller.statusText.value.contains("ALERT")
                      ? Colors.red
                      : Colors.grey[700],
                ),
              )),

              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: () => controller.startMonitoring(),
                icon: const Icon(Icons.refresh),
                label: const Text("Scan Now"),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12)
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}