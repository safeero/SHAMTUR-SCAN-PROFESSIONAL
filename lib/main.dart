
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

final ValueNotifier<String> connectionType =
    ValueNotifier<String>('Bluetooth');

final ValueNotifier<bool> deviceConnected =
    ValueNotifier<bool>(false);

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
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void openAccess(BuildContext context, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AccessPage(title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const SizedBox(height: 25),
                Container(
                  width: 105,
                  height: 105,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: panelColor,
                    border: Border.all(
                      color: cyanColor,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.car_repair,
                    size: 58,
                    color: cyanColor,
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'SHAMTUR SCAN',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: cyanColor,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'PROFESSIONAL DIAGNOSTIC SYSTEM',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: panelColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: purpleColor.withOpacity(0.6),
                    ),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        'ADVANCED VEHICLE DIAGNOSTICS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: cyanColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      FeatureItem(
                        icon: Icons.car_repair,
                        title: 'Professional DTC Diagnostics',
                      ),
                      FeatureItem(
                        icon: Icons.monitor_heart,
                        title: 'Live Vehicle Data',
                      ),
                      FeatureItem(
                        icon: Icons.battery_charging_full,
                        title: 'EV / Hybrid Battery Analysis',
                      ),
                      FeatureItem(
                        icon: Icons.memory,
                        title: 'ECU Programming',
                      ),
                      FeatureItem(
                        icon: Icons.settings,
                        title: 'Advanced Service Functions',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                _welcomeButton(
                  context,
                  'تسجيل الدخول',
                  Icons.login,
                  () => openAccess(context, 'تسجيل الدخول'),
                ),
                const SizedBox(height: 12),
                _welcomeButton(
                  context,
                  'اشتراك جديد',
                  Icons.person_add_alt_1,
                  () => openAccess(context, 'اشتراك جديد'),
                ),
                const SizedBox(height: 12),
                _welcomeButton(
                  context,
                  'تفعيل اشتراك موجود',
                  Icons.verified_user_outlined,
                  () => openAccess(context, 'تفعيل اشتراك موجود'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'سيتم تفعيل التجربة المجانية بعد ربط خادم الترخيص.',
                          ),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: purpleColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text(
                      'تجربة مجانية لمدة 24 ساعة',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'SHAMTUR SCAN PROFESSIONAL',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _welcomeButton(
  BuildContext context,
  String title,
  IconData icon,
  VoidCallback onPressed,
) {
  return SizedBox(
    width: double.infinity,
    height: 54,
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: panelColor,
        foregroundColor: cyanColor,
        side: BorderSide(
          color: cyanColor.withOpacity(0.55),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
    ),
  );
}

class FeatureItem extends StatelessWidget {
  const FeatureItem({
    super.key,
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, color: cyanColor, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
              ),
            ),
          ),
          const Icon(
            Icons.check_circle_outline,
            color: Colors.greenAccent,
            size: 17,
          ),
        ],
      ),
    );
  }
}

class AccessPage extends StatefulWidget {
  const AccessPage({
    super.key,
    required this.title,
  });

  final String title;

  @override
  State<AccessPage> createState() => _AccessPageState();
}

class _AccessPageState extends State<AccessPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLogin = widget.title == 'تسجيل الدخول';

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.lock_outline,
                  color: cyanColor,
                  size: 58,
                ),
                const SizedBox(height: 20),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: cyanColor,
                  ),
                ),
                const SizedBox(height: 28),
                const Text('رقم الهاتف'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    hintText: '+905xxxxxxxxx',
                    prefixIcon: const Icon(Icons.phone),
                    filled: true,
                    fillColor: panelColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال رقم الهاتف';
                    }
                    if (value.trim().length < 8) {
                      return 'رقم الهاتف غير مكتمل';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                const Text('كلمة المرور'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _hidePassword,
                  decoration: InputDecoration(
                    hintText: 'أدخل كلمة المرور',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _hidePassword = !_hidePassword;
                        });
                      },
                      icon: Icon(
                        _hidePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                    filled: true,
                    fillColor: panelColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال كلمة المرور';
                    }
                    if (value.length < 6) {
                      return 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'تم التحقق من البيانات. '
                              'يلزم ربط خادم الحسابات لتسجيل الدخول الفعلي.',
                            ),
                          ),
                        );
                      }
                    },
                    child: Text(
                      isLogin ? 'تسجيل الدخول' : 'متابعة',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'سيتم ربط هذه الصفحة بخادم الحسابات '
                  'والتحقق الآمن في المرحلة التالية.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: mutedColor,
                    height: 1.6,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// HOME SCREEN
// ======================================================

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
                  builder: (_) => const SettingsScreen(),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PROFESSIONAL DIAGNOSTIC SYSTEM',
                    style: TextStyle(
                      color: Color(0xFF62E8FF),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Vehicle: Not selected',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<bool>(
                    valueListenable: deviceConnected,
                    builder: (context, connected, _) {
                      return Row(
                        children: [
                          Icon(
                            connected
                                ? Icons.bluetooth_connected
                                : Icons.bluetooth_disabled,
                            color: connected
                                ? Colors.greenAccent
                                : Colors.orange,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              connected
                                  ? 'OBD2 / VCI: Connected'
                                  : 'OBD2 / VCI: Not connected',
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Connection selection is available. '
                    'Real device communication is not enabled yet.',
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
                  onTap: () {
                    openModule(context, module.title);
                  },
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
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 150,
                    color: panelColor,
                    child: const Center(
                      child: Icon(
                        Icons.directions_car,
                        color: cyanColor,
                        size: 65,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// SETTINGS SCREEN
// ======================================================

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const methods = [
    ('Bluetooth', Icons.bluetooth),
    ('USB', Icons.usb),
    ('Wi-Fi', Icons.wifi),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SETTINGS'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionHeader(
              Icons.settings,
              'CONNECTION SETTINGS',
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: panelColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select connection method',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Choose how your diagnostic interface '
                    'will connect to the application.',
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<String>(
                    valueListenable: connectionType,
                    builder: (context, selected, _) {
                      return Column(
                        children: methods.map((method) {
                          final name = method.$1;
                          final icon = method.$2;

                          return RadioListTile<String>(
                            value: name,
                            groupValue: selected,
                            activeColor: cyanColor,
                            secondary: Icon(
                              icon,
                              color: cyanColor,
                            ),
                            title: Text(name),
                            subtitle: Text(
                              name == 'Bluetooth'
                                  ? 'Wireless Bluetooth devices'
                                  : name == 'USB'
                                      ? 'USB diagnostic interfaces'
                                      : 'Wi-Fi diagnostic interfaces',
                              style: const TextStyle(
                                color: mutedColor,
                                fontSize: 11,
                              ),
                            ),
                            onChanged: (value) {
                              if (value != null) {
                                connectionType.value = value;
                                deviceConnected.value = false;
                              }
                            },
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _sectionHeader(
              Icons.devices,
              'DEVICE STATUS',
            ),
            const SizedBox(height: 12),
            _infoPanel(
              children: [
                ValueListenableBuilder<String>(
                  valueListenable: connectionType,
                  builder: (context, method, _) {
                    return _InfoRow(
                      icon: Icons.settings_input_component,
                      label: 'Selected method',
                      value: method,
                    );
                  },
                ),
                const Divider(color: Colors.white12),
                ValueListenableBuilder<bool>(
                  valueListenable: deviceConnected,
                  builder: (context, connected, _) {
                    return _InfoRow(
                      icon: Icons.circle,
                      label: 'Device status',
                      value: connected
                          ? 'Connected'
                          : 'Not connected',
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            _notice(
              'The connection methods are currently '
              'selection options only. Device discovery, '
              'pairing and data communication require '
              'compatible hardware drivers and protocols.',
            ),
            const SizedBox(height: 22),
            _sectionHeader(
              Icons.info_outline,
              'APPLICATION INFORMATION',
            ),
            const SizedBox(height: 12),
            _infoPanel(
              children: const [
                _InfoRow(
                  icon: Icons.apps,
                  label: 'Application',
                  value: 'SHAMTUR SCAN',
                ),
                Divider(color: Colors.white12),
                _InfoRow(
                  icon: Icons.verified,
                  label: 'Version',
                  value: '1.0.0',
                ),
                Divider(color: Colors.white12),
                _InfoRow(
                  icon: Icons.language,
                  label: 'Platform',
                  value: 'Android / Windows planned',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DtcDiagnosticsScreen extends StatelessWidget {
  const DtcDiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: panelColor,
        foregroundColor: Colors.white,
        title: const Text(
          'DTC DIAGNOSTICS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionHeader(
              Icons.directions_car,
              'VEHICLE INFORMATION',
            ),
            _infoPanel(
              children: const [
                _InfoRow(
                  label: 'Vehicle',
                  value: 'Not identified',
                ),
                _InfoRow(
                  label: 'VIN',
                  value: 'Not available',
                ),
                _InfoRow(
                  label: 'Mileage',
                  value: 'Not available',
                ),
              ],
            ),
            const SizedBox(height: 22),

            _sectionHeader(
              Icons.bluetooth_connected,
              'DIAGNOSTIC CONNECTION',
            ),
            _infoPanel(
              children: [
                ValueListenableBuilder<String>(
                  valueListenable: connectionType,
                  builder: (context, value, child) {
                    return _InfoRow(
                      label: 'Connection Type',
                      value: value,
                    );
                  },
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: deviceConnected,
                  builder: (context, connected, child) {
                    return _InfoRow(
                      label: 'Device Status',
                      value: connected ? 'Connected' : 'Disconnected',
                      valueColor:
                          connected ? Colors.greenAccent : Colors.orangeAccent,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 22),

            _sectionHeader(
              Icons.search,
              'FAULT CODE SCANNER',
            ),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: panelColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: cyanColor.withOpacity(0.25),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.car_repair,
                    color: cyanColor,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'READY TO SCAN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Connect a compatible OBD2 / VCI diagnostic '
                    'device to begin scanning the vehicle.',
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
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('SCAN VEHICLE'),
                      style: FilledButton.styleFrom(
                        backgroundColor: cyanColor,
                        foregroundColor: bgColor,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scanning unavailable - OBD2 integration required',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            _sectionHeader(
              Icons.warning_amber_rounded,
              'DIAGNOSTIC TROUBLE CODES',
            ),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: panelColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    color: mutedColor,
                    size: 42,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'NO DIAGNOSTIC DATA',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'No fault codes are available yet.',
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _notice(
              'Development mode: Real vehicle diagnostics require '
              'OBD2 hardware integration and communication protocols.',
            ),
          ],
        ),
      ),
    );
  }
}

Widget _sectionHeader(IconData icon, String title) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Icon(
          icon,
          color: cyanColor,
          size: 20,
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
          ),
        ),
      ],
    ),
  );
}

Widget _infoPanel({
  required List<Widget> children,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 15,
      vertical: 6,
    ),
    decoration: BoxDecoration(
      color: panelColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: Colors.white.withOpacity(0.08),
      ),
    ),
    child: Column(
      children: children,
    ),
  );
}

Widget _notice(String message) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: purpleColor.withOpacity(0.12),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: purpleColor.withOpacity(0.35),
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.info_outline,
          color: cyanColor,
          size: 20,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: TextStyle(
              color: mutedColor,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: mutedColor,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: panelColor,
        foregroundColor: Colors.white,
        title: Text(title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.construction,
                color: cyanColor,
                size: 58,
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'This module is under development.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: mutedColor,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
