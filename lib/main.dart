import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShamturScanApp());
}

class ShamturScanApp extends StatelessWidget {
  const ShamturScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SHAMTUR SCAN PROFESSIONAL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF080D1B),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00D9FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const modules = <({String title, IconData icon, String? image})>[
    (title: 'DTC Diagnostics', icon: Icons.car_repair, image: 'assets/images/dtc_diagnostics.jpg'),
    (title: 'Live Data', icon: Icons.monitor_heart, image: null),
    (title: 'EV / Hybrid Battery', icon: Icons.battery_charging_full, image: null),
    (title: 'ECU Programming', icon: Icons.memory, image: 'assets/images/programming_center.jpg'),
    (title: 'ABS / ESP', icon: Icons.speed, image: null),
    (title: 'Airbag', icon: Icons.air, image: null),
    (title: 'BCM', icon: Icons.electrical_services, image: null),
    (title: 'TCU', icon: Icons.settings, image: null),
    (title: 'Key Programming', icon: Icons.key, image: null),
    (title: 'Service Functions', icon: Icons.build, image: null),
    (title: 'Diagnostic Reports', icon: Icons.description, image: 'assets/images/diagnostic_report.webp'),
    (title: 'History', icon: Icons.history, image: 'assets/images/dtc_reports_overview.jpg'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SHAMTUR SCAN', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.4)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlaceholderScreen(title: 'Settings'))),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF00D9FF).withOpacity(.65)),
                gradient: const LinearGradient(
                  colors: [Color(0xFF142B49), Color(0xFF17112F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PROFESSIONAL DIAGNOSTIC SYSTEM', style: TextStyle(color: Color(0xFF62E8FF), fontWeight: FontWeight.bold)),
                  SizedBox(height: 14),
                  Text('Vehicle: Not selected', style: TextStyle(fontSize: 16)),
                  SizedBox(height: 6),
                  Row(children: [
                    Icon(Icons.bluetooth_disabled, color: Colors.orange, size: 18),
                    SizedBox(width: 8),
                    Text('OBD2 / VCI: Not connected'),
                    Spacer(),
                    Icon(Icons.battery_unknown, color: Colors.orange, size: 18),
                    SizedBox(width: 5),
                    Text('—'),
                  ]),
                  SizedBox(height: 10),
                  Text('Demo status only • No real vehicle connection', style: TextStyle(color: Colors.orangeAccent, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text('DIAGNOSTIC & PROGRAMMING MODULES', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: .7)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: modules.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.28,
              ),
              itemBuilder: (context, index) {
                final module = modules[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlaceholderScreen(title: module.title))),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF111D32),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF6B5BCE).withOpacity(.7)),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(module.icon, color: const Color(0xFF35DFFF), size: 30),
                        const SizedBox(height: 10),
                        Text(module.title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 5),
                        const Text('Demo interface', style: TextStyle(color: Colors.orangeAccent, fontSize: 11)),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset('assets/images/vehicle_image_details.webp', height: 150, fit: BoxFit.cover),
            ),
          ],
        ),
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(
      child: Text('$title\\nDemo screen - real vehicle functions are not implemented.',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 17)),
    ),
  );
}
