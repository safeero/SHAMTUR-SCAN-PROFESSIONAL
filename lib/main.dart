import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

bool firebaseInitialized = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // محاولة تهيئة Firebase دون منع التطبيق من الفتح عند غياب الإعدادات.
  try {
    await Firebase.initializeApp();
    firebaseInitialized = true;
    debugPrint('Firebase initialized successfully.');
  } catch (error) {
    debugPrint('Firebase initialization skipped: $error');
  }

  runApp(const ShamturScanApp());
}

const Color bgColor = Color(0xFF080D1B);
const Color panelColor = Color(0xFF111D32);
const Color cyanColor = Color(0xFF35DFFF);
const Color purpleColor = Color(0xFF7566D9);
const Color mutedColor = Color(0xFF9BAAC2);

// اختيار طريقة الاتصال لا يعني أن الجهاز متصل فعلياً.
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

// WELCOME SCREEN

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void openPage(BuildContext context, String page) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AccessPage(title: page),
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.car_repair,
                  color: cyanColor,
                  size: 76,
                ),
                const SizedBox(height: 18),
                const Text(
                  'SHAMTUR SCAN',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: cyanColor,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const Text(
                  'PROFESSIONAL',
                  style: TextStyle(
                    color: purpleColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'نظام احترافي لفحص وتشخيص السيارات',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedColor),
                ),
                const SizedBox(height: 30),
                _welcomeFeature(
                  Icons.car_repair,
                  'تشخيص أعطال السيارات',
                ),
                _welcomeFeature(
                  Icons.monitor_heart,
                  'عرض بيانات المحرك الحية',
                ),
                _welcomeFeature(
                  Icons.battery_charging_full,
                  'فحص بطاريات السيارات الهجينة',
                ),
                _welcomeFeature(
                  Icons.build,
                  'وظائف الصيانة والخدمة',
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () =>
                        openPage(context, 'تسجيل الدخول'),
                    child: const Text('تسجيل الدخول'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () =>
                        openPage(context, 'اشتراك جديد'),
                    child: const Text('اشتراك جديد'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () =>
                        openPage(context, 'تفعيل اشتراك موجود'),
                    child: const Text('تفعيل اشتراك موجود'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonal(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('التجربة المجانية'),
                          content: const Text(
                            'التجربة المجانية لمدة 24 ساعة ستتوفر بعد ربط التطبيق بالخادم والتحقق من أهلية الجهاز.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(context),
                              child: const Text('حسنًا'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text(
                      'تجربة مجانية لمدة 24 ساعة',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'التجربة المجانية مرة واحدة لكل جهاز',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _welcomeFeature(
    IconData icon,
    String title,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: cyanColor, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ACCESS PAGE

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
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!firebaseInitialized) {
      _showMessage(
        'Firebase غير مهيأ. يجب إضافة إعدادات Firebase الخاصة بالتطبيق أولاً.',
      );
      return;
    }

    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final isLogin = widget.title == 'تسجيل الدخول';
    final isSignup = widget.title == 'اشتراك جديد';

    try {
      if (isSignup) {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        await credential.user?.sendEmailVerification();

        _showMessage(
          'تم إنشاء الحساب. أرسلنا رسالة تحقق إلى بريدك الإلكتروني. '
          'افتح الرسالة وأكّد بريدك قبل تسجيل الدخول.',
        );
      } else {
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        final user = credential.user;
        await user?.reload();

        if (user != null && !user.emailVerified) {
          await user.sendEmailVerification();
          _showMessage(
            'يجب تأكيد البريد الإلكتروني أولاً. أرسلنا لك رسالة تحقق جديدة.',
          );
          await FirebaseAuth.instance.signOut();
        } else if (isLogin) {
          _showMessage(
            'تم تسجيل الدخول والتحقق من البريد بنجاح. '
            'لكن الانتقال إلى وظائف التطبيق يتطلب التحقق من صلاحية الاشتراك.',
          );
        } else {
          _showMessage(
            'تم التحقق من الحساب. تفعيل الاشتراك يتطلب ربط نظام الاشتراكات '
            'والتحقق من رمز أو صلاحية الاشتراك.',
          );
        }
      }
    } on FirebaseAuthException catch (error) {
      String message;
      switch (error.code) {
        case 'email-already-in-use':
          message = 'هذا البريد الإلكتروني مسجل مسبقاً.';
          break;
        case 'invalid-email':
          message = 'صيغة البريد الإلكتروني غير صحيحة.';
          break;
        case 'weak-password':
          message = 'كلمة المرور ضعيفة. استخدم 6 أحرف على الأقل.';
          break;
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
          break;
        case 'too-many-requests':
          message = 'محاولات كثيرة. حاول مرة أخرى لاحقاً.';
          break;
        case 'network-request-failed':
          message = 'تعذر الاتصال بالإنترنت. تحقق من الاتصال وحاول مجدداً.';
          break;
        case 'operation-not-allowed':
          message = 'تسجيل الدخول بالبريد غير مفعّل في إعدادات Firebase.';
          break;
        default:
          message = 'تعذر إكمال العملية: ${error.message ?? error.code}';
      }
      _showMessage(message);
    } catch (error) {
      _showMessage('حدث خطأ غير متوقع: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLogin = widget.title == 'تسجيل الدخول';
    final isSignup = widget.title == 'اشتراك جديد';
    final actionLabel = isLogin
        ? 'تسجيل الدخول'
        : isSignup
            ? 'إنشاء حساب'
            : 'التحقق من الحساب';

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
                const Text(
                  'البريد الإلكتروني',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  autocorrect: false,
                  decoration: InputDecoration(
                    hintText: 'example@email.com',
                    prefixIcon: const Icon(Icons.email_outlined),
                    filled: true,
                    fillColor: panelColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) {
                      return 'يرجى إدخال البريد الإلكتروني';
                    }
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(email)) {
                      return 'يرجى إدخال بريد إلكتروني صحيح';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  'كلمة المرور',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _hidePassword,
                  decoration: InputDecoration(
                    hintText: 'أدخل كلمة المرور',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() => _hidePassword = !_hidePassword);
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
                    onPressed: _isLoading ? null : _submit,
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            actionLabel,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isSignup
                      ? 'سيتم إنشاء حساب باستخدام البريد الإلكتروني. '
                          'يجب تأكيد البريد قبل تسجيل الدخول.'
                      : 'يتم التحقق من البريد وكلمة المرور عبر Firebase. '
                          'صلاحية الاشتراك والتجربة المجانية تحتاجان نظام '
                          'اشتراكات منفصلاً.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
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

// HOME SCREEN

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
                  onTap: () =>
                      openModule(context, module.title),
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

// SETTINGS SCREEN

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
                  value: 'Android Only',
                ),
              ],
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
              children: [
                ValueListenableBuilder<String>(
                  valueListenable: connectionType,
                  builder: (context, method, _) {
                    return _InfoRow(
                      icon: method == 'Bluetooth'
                          ? Icons.bluetooth
                          : method == 'USB'
                              ? Icons.usb
                              : Icons.wifi,
                      label: 'Connection method',
                      value: method,
                    );
                  },
                ),
                const Divider(color: Colors.white12),
                ValueListenableBuilder<bool>(
                  valueListenable: deviceConnected,
                  builder: (context, connected, _) {
                    return Row(
                      children: [
                        Icon(
                          connected
                              ? Icons.check_circle
                              : Icons.bluetooth_disabled,
                          color: connected
                              ? Colors.greenAccent
                              : Colors.orangeAccent,
                          size: 23,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            connected
                                ? 'Device connected'
                                : 'Device not connected',
                            style: TextStyle(
                              color: connected
                                  ? Colors.greenAccent
                                  : Colors.orangeAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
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
                    'A compatible OBD2 / VCI device and '
                    'working communication driver are '
                    'required to read real vehicle codes.',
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
                    'Scanning unavailable • No active device driver',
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
            _infoPanel(
              children: const [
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
                  'Real results will appear here after '
                  'a successful vehicle scan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _notice(
              'DEVELOPMENT MODE: This screen does not '
              'communicate with a real vehicle yet. '
              'No fault codes are generated or cleared.',
            ),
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

Widget _notice(String message) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFF302719),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: Colors.orange.withOpacity(0.5),
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.info_outline,
          color: Colors.orangeAccent,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: Colors.orangeAccent,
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
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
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
