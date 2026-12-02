
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShamturScanApp());
}

const Color bgColor = Color(0xFF080D1B);
const Color panelColor = Color(0xFF111D32);
const Color cyanColor = Color(0xFF35DFFF);
const Color purpleColor = Color(0xFF7566D9);
const Color mutedColor = Color(0xFF9BAAC2);

class ShamturScanApp extends StatelessWidget {
  const ShamturScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SHAMTUR SCAN PROFESSIONAL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: cyanColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: bgColor,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const modules = <({String title, IconData icon})>[
    (title: 'DTC Diagnostics', icon: Icons.car_repair),
    (title: 'Live Data', icon: Icons.monitor_heart),
    (title: 'EV / Hybrid Battery', icon: Icons.battery_charging_full),
    (title: 'ECU Programming', icon: Icons.memory),
    (title: 'ABS / ESP', icon: Icons.speed),
    (title: 'Airbag', icon: Icons.air),
    (title: 'BCM', icon: Icons.electrical_services),
    (title: 'TCU', icon: Icons.settings),
    (title: 'Key Programming', icon: Icons.key),
    (title: 'Service Functions', icon: Icons.build),
    (title: 'Diagnostic Reports', icon: Icons.description),
    (title: 'History', icon: Icons.history),
  ];

  void openModule(BuildContext context, String title) {
    if (title == 'DTC Diagnostics') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const DtcDiagnosticsScreen(),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlaceholderScreen(title: title),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SHAMTUR SCAN',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.4,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const PlaceholderScreen(title: 'Settings'),
                ),
              );
            },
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
                border: Border.all(
                  color: cyanColor.withOpacity(0.65),
                ),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF142B49),
                    Color(0xFF17112F),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PROFESSIONAL DIAGNOSTIC SYSTEM',
                    style: TextStyle(
                      color: Color(0xFF62E8FF),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Vehicle: Not selected',
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.bluetooth_disabled,
                        color: Colors.orange,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text('OBD2 / VCI: Not connected'),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Demo status only • No real vehicle connection',
                    style: TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'DIAGNOSTIC & PROGRAMMING MODULES',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: modules.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.28,
              ),
              itemBuilder: (context, index) {
                final module = modules[index];

                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => openModule(context, module.title),
                  child: Container(
                    decoration: BoxDecoration(
                      color: panelColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: purpleColor.withOpacity(0.7),
                      ),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          module.icon,
                          color: cyanColor,
                          size: 30,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          module.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Open Module',
                          style: TextStyle(
                            color: Colors.orangeAccent,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/vehicle_image_details.webp',
                height: 150,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// DTC DIAGNOSTICS SCREEN

class DtcDiagnosticsScreen extends StatelessWidget {
  const DtcDiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DTC DIAGNOSTICS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionHeader(
              Icons.car_repair,
              'VEHICLE INFORMATION',
            ),
            const SizedBox(height: 12),
            _infoPanel(
              children: const [
                _InfoRow(
                  icon: Icons.directions_car,
                  label: 'Vehicle',
                  value: 'Not selected',
                ),
                Divider(color: Colors.white12),
                _InfoRow(
                  icon: Icons.confirmation_number,
                  label: 'VIN',
                  value: 'Not available',
                ),
                Divider(color: Colors.white12),
                _InfoRow(
                  icon: Icons.speed,
                  label: 'Mileage',
                  value: 'Not available',
                ),
              ],
            ),
            const SizedBox(height: 22),
            _sectionHeader(
              Icons.bluetooth,
              'DIAGNOSTIC CONNECTION',
            ),
            const SizedBox(height: 12),
            _infoPanel(
              children: const [
                Row(
                  children: [
                    Icon(
                      Icons.bluetooth_disabled,
                      color: Colors.orangeAccent,
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'OBD2 / VCI',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Device not connected',
                            style: TextStyle(
                              color: Colors.orangeAccent,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.circle,
                      color: Colors.orange,
                      size: 11,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 22),
            _sectionHeader(
              Icons.document_scanner,
              'FAULT CODE SCANNER',
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: panelColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: purpleColor.withOpacity(0.65),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.manage_search,
                    color: cyanColor,
                    size: 54,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'READY FOR DIAGNOSTICS',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Connect a compatible OBD2 / VCI device '
                    'to read real vehicle diagnostic trouble codes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.search),
                      label: const Text('SCAN VEHICLE'),
                      style: FilledButton.styleFrom(
                        backgroundColor: cyanColor,
                        foregroundColor: bgColor,
                        disabledBackgroundColor:
                            Colors.blueGrey.shade800,
                        disabledForegroundColor: Colors.white60,
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Scanning unavailable • OBD2 not connected',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _sectionHeader(
              Icons.error_outline,
              'DIAGNOSTIC TROUBLE CODES',
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: 28,
                horizontal: 16,
              ),
              decoration: BoxDecoration(
                color: panelColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white12,
                ),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    color: mutedColor,
                    size: 42,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'NO DIAGNOSTIC DATA',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'No fault codes have been retrieved. '
                    'Connect to a vehicle and perform a scan '
                    'to display actual results here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF302719),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.5),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.orangeAccent,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'DEMO MODE: This screen does not '
                      'communicate with a real vehicle yet. '
                      'No fault codes are being generated '
                      'or cleared.',
                      style: TextStyle(
                        color: Colors.orangeAccent,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// REUSABLE UI COMPONENTS

Widget _sectionHeader(IconData icon, String title) {
  return Row(
    children: [
      Icon(
        icon,
        color: cyanColor,
        size: 21,
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
            fontSize: 14,
          ),
        ),
      ),
    ],
  );
}

Widget _infoPanel({required List<Widget> children}) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: panelColor,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.white12),
    ),
    child: Column(
      children: children,
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: cyanColor,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: mutedColor,
              fontSize: 13,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// OTHER MODULES

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.construction,
                color: cyanColor,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'This module is under development. '
                'Real vehicle functions are not enabled yet.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: mutedColor,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
