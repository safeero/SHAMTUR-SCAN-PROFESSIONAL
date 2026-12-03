import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool firebaseInitialized = false;

const Color bgColor = Color(0xFF080D1B);
const Color panelColor = Color(0xFF111D32);
const Color cyanColor = Color(0xFF35DFFF);
const Color purpleColor = Color(0xFF7566D9);
const Color mutedColor = Color(0xFF9BAAC2);

final ValueNotifier<String> connectionType =
    ValueNotifier<String>('Bluetooth');
final ValueNotifier<bool> deviceConnected =
    ValueNotifier<bool>(false);

final ValueNotifier<Locale> appLocale =
    ValueNotifier<Locale>(const Locale('ar'));

Future<void> changeLanguage(String languageCode) async {
  final locale = Locale(languageCode);
  appLocale.value = locale;

  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('app_language', languageCode);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    firebaseInitialized = true;
    debugPrint('Firebase initialized successfully.');
  } catch (error) {
    debugPrint('Firebase initialization failed: $error');
  }

  try {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString('app_language') ?? 'ar';

    if (['ar', 'en', 'tr'].contains(savedLanguage)) {
      appLocale.value = Locale(savedLanguage);
    }
  } catch (error) {
    debugPrint('Language preference loading failed: $error');
  }

  runApp(const ShamturScanApp());
}

// TRANSLATIONS

const Map<String, Map<String, String>> translations = {
  'ar': {
    'welcome_desc': 'نظام احترافي لفحص وتشخيص السيارات',
    'feature_dtc': 'تشخيص أعطال السيارات',
    'feature_live': 'عرض بيانات المحرك الحية',
    'feature_battery': 'فحص بطاريات السيارات الهجينة',
    'feature_service': 'وظائف الصيانة والخدمة',
    'login': 'تسجيل الدخول',
    'signup': 'إنشاء حساب جديد',
    'activate': 'دخول الحساب',
    'trial': 'تجربة مجانية لمدة 24 ساعة',
    'trial_title': 'التجربة المجانية',
    'trial_message': 'التجربة المجانية لمدة 24 ساعة غير متاحة حالياً.',
    'ok': 'حسنًا',
    'trial_once': 'يمكنك استخدام التطبيق مجاناً بعد تأكيد بريدك الإلكتروني',
    'language': 'اللغة',
    'settings': 'الإعدادات',
    'connection_settings': 'إعدادات الاتصال',
    'select_connection': 'اختر طريقة الاتصال',
    'connection_desc': 'اختر طريقة اتصال واجهة التشخيص بالتطبيق.',
    'bluetooth_desc': 'أجهزة بلوتوث لاسلكية',
    'usb_desc': 'واجهات تشخيص USB',
    'wifi_desc': 'واجهات تشخيص Wi-Fi',
    'device_status': 'حالة الجهاز',
    'selected_method': 'طريقة الاتصال المختارة',
    'connected': 'متصل',
    'not_connected': 'غير متصل',
    'application_info': 'معلومات التطبيق',
    'application': 'التطبيق',
    'version': 'الإصدار',
    'platform': 'النظام',
    'android_only': 'أندرويد فقط',
    'connection_notice': 'طرق الاتصال حالياً خيارات اختيار فقط. يتطلب اكتشاف الأجهزة والاقتران ونقل البيانات برامج تشغيل وبروتوكولات متوافقة.',
    'vehicle': 'المركبة',
    'not_selected': 'لم يتم الاختيار',
    'vin': 'رقم الهيكل VIN',
    'not_available': 'غير متوفر',
    'mileage': 'المسافة المقطوعة',
    'connection': 'الاتصال التشخيصي',
    'connection_method': 'طريقة الاتصال',
    'device_connected': 'الجهاز متصل',
    'device_not_connected': 'الجهاز غير متصل',
    'scanner': 'ماسح رموز الأعطال',
    'ready': 'جاهز للتشخيص',
    'scanner_desc': 'يلزم جهاز OBD2 / VCI متوافق وبرنامج اتصال فعال لقراءة رموز أعطال السيارة الحقيقية.',
    'scan_vehicle': 'فحص السيارة',
    'scan_unavailable': 'الفحص غير متاح • لا يوجد برنامج تشغيل نشط',
    'fault_codes': 'رموز أعطال التشخيص',
    'no_data': 'لا توجد بيانات تشخيصية',
    'no_codes': 'لم يتم استرجاع أي رموز أعطال. ستظهر النتائج الحقيقية هنا بعد نجاح فحص السيارة.',
    'development_notice': 'وضع التطوير: هذه الشاشة لا تتصل بسيارة حقيقية حالياً. لا يتم إنشاء رموز الأعطال أو مسحها.',
    'vehicle_info': 'معلومات المركبة',
    'diagnostic_connection': 'الاتصال التشخيصي',
    'professional_system': 'نظام التشخيص الاحترافي',
    'vehicle_not_selected': 'المركبة: لم يتم الاختيار',
    'obd_connected': 'OBD2 / VCI: متصل',
    'obd_not_connected': 'OBD2 / VCI: غير متصل',
    'connection_selection_notice': 'اختيار طريقة الاتصال متاح. الاتصال الحقيقي بالجهاز غير مفعّل بعد.',
    'modules': 'وحدات التشخيص والبرمجة',
    'open_module': 'فتح الوحدة',
    'dtc': 'تشخيص الأعطال DTC',
    'live': 'البيانات الحية',
    'ev': 'بطارية كهربائية / هجينة',
    'ecu': 'برمجة ECU',
    'abs': 'ABS / ESP',
    'airbag': 'الوسائد الهوائية',
    'bcm': 'وحدة BCM',
    'tcu': 'وحدة TCU',
    'key': 'برمجة المفاتيح',
    'service': 'وظائف الصيانة',
    'reports': 'تقارير التشخيص',
    'history': 'السجل',
    'under_development': 'هذه الوحدة قيد التطوير. وظائف السيارة الحقيقية غير مفعّلة بعد.',
    'email': 'البريد الإلكتروني',
    'password': 'كلمة المرور',
    'email_hint': 'example@email.com',
    'password_hint': 'أدخل كلمة المرور',
    'enter_email': 'يرجى إدخال البريد الإلكتروني',
    'invalid_email': 'يرجى إدخال بريد إلكتروني صحيح',
    'enter_password': 'يرجى إدخال كلمة المرور',
    'short_password': 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل',
    'create_account': 'إنشاء حساب',
    'verify_account': 'تسجيل الدخول',
    'firebase_missing': 'Firebase غير مهيأ. يجب إضافة إعدادات Firebase الخاصة بالتطبيق أولاً.',
    'signup_success': 'تم إنشاء الحساب. أرسلنا رسالة تحقق إلى بريدك الإلكتروني. أكّد بريدك ثم سجّل الدخول.',
    'email_unverified': 'يجب تأكيد البريد الإلكتروني أولاً. أرسلنا لك رسالة تحقق جديدة.',
    'login_success': 'تم تسجيل الدخول بنجاح. أهلاً بك في SHAMTUR SCAN.',
    'activation_message': 'تم تسجيل الدخول بنجاح.',
    'email_exists': 'هذا البريد الإلكتروني مسجل مسبقاً.',
    'bad_email': 'صيغة البريد الإلكتروني غير صحيحة.',
    'weak_password': 'كلمة المرور ضعيفة. استخدم 6 أحرف على الأقل.',
    'wrong_credentials': 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    'too_many': 'محاولات كثيرة. حاول مرة أخرى لاحقاً.',
    'network_error': 'تعذر الاتصال بالإنترنت. تحقق من الاتصال وحاول مجدداً.',
    'operation_disabled': 'تسجيل الدخول بالبريد غير مفعّل في إعدادات Firebase.',
    'unexpected_error': 'حدث خطأ غير متوقع',
    'signup_note': 'أنشئ حساباً باستخدام بريدك الإلكتروني، ثم أكّد البريد قبل تسجيل الدخول.',
    'login_note': 'الدخول إلى التطبيق مجاني بعد تأكيد البريد الإلكتروني.',
  },

  'en': {
    'welcome_desc': 'Professional vehicle inspection and diagnostic system',
    'feature_dtc': 'Vehicle fault diagnostics',
    'feature_live': 'Live engine data',
    'feature_battery': 'EV and hybrid battery inspection',
    'feature_service': 'Maintenance and service functions',
    'login': 'Login',
    'signup': 'Create New Account',
    'activate': 'Account Login',
    'trial': '24-Hour Free Trial',
    'trial_title': 'Free Trial',
    'trial_message': 'The 24-hour free trial is not currently available.',
    'ok': 'OK',
    'trial_once': 'Use the app for free after verifying your email',
    'language': 'Language',
    'settings': 'Settings',
    'connection_settings': 'Connection Settings',
    'select_connection': 'Select connection method',
    'connection_desc': 'Choose how your diagnostic interface will connect to the application.',
    'bluetooth_desc': 'Wireless Bluetooth devices',
    'usb_desc': 'USB diagnostic interfaces',
    'wifi_desc': 'Wi-Fi diagnostic interfaces',
    'device_status': 'Device Status',
    'selected_method': 'Selected method',
    'connected': 'Connected',
    'not_connected': 'Not connected',
    'application_info': 'Application Information',
    'application': 'Application',
    'version': 'Version',
    'platform': 'Platform',
    'android_only': 'Android Only',
    'connection_notice': 'Connection methods are currently selection options only. Device discovery, pairing and data communication require compatible hardware drivers and protocols.',
    'vehicle': 'Vehicle',
    'not_selected': 'Not selected',
    'vin': 'VIN',
    'not_available': 'Not available',
    'mileage': 'Mileage',
    'connection': 'Diagnostic Connection',
    'connection_method': 'Connection method',
    'device_connected': 'Device connected',
    'device_not_connected': 'Device not connected',
    'scanner': 'Fault Code Scanner',
    'ready': 'READY FOR DIAGNOSTICS',
    'scanner_desc': 'A compatible OBD2 / VCI device and working communication driver are required to read real vehicle codes.',
    'scan_vehicle': 'SCAN VEHICLE',
    'scan_unavailable': 'Scanning unavailable • No active device driver',
    'fault_codes': 'DIAGNOSTIC TROUBLE CODES',
    'no_data': 'NO DIAGNOSTIC DATA',
    'no_codes': 'No fault codes have been retrieved. Real results will appear here after a successful vehicle scan.',
    'development_notice': 'DEVELOPMENT MODE: This screen does not communicate with a real vehicle yet. No fault codes are generated or cleared.',
    'vehicle_info': 'VEHICLE INFORMATION',
    'diagnostic_connection': 'DIAGNOSTIC CONNECTION',
    'professional_system': 'PROFESSIONAL DIAGNOSTIC SYSTEM',
    'vehicle_not_selected': 'Vehicle: Not selected',
    'obd_connected': 'OBD2 / VCI: Connected',
    'obd_not_connected': 'OBD2 / VCI: Not connected',
    'connection_selection_notice': 'Connection selection is available. Real device communication is not enabled yet.',
    'modules': 'DIAGNOSTIC & PROGRAMMING MODULES',
    'open_module': 'Open Module',
    'dtc': 'DTC Diagnostics',
    'live': 'Live Data',
    'ev': 'EV / Hybrid Battery',
    'ecu': 'ECU Programming',
    'abs': 'ABS / ESP',
    'airbag': 'Airbag',
    'bcm': 'BCM',
    'tcu': 'TCU',
    'key': 'Key Programming',
    'service': 'Service Functions',
    'reports': 'Diagnostic Reports',
    'history': 'History',
    'under_development': 'This module is under development. Real vehicle functions are not enabled yet.',
    'email': 'Email Address',
    'password': 'Password',
    'email_hint': 'example@email.com',
    'password_hint': 'Enter your password',
    'enter_email': 'Please enter your email address',
    'invalid_email': 'Please enter a valid email address',
    'enter_password': 'Please enter your password',
    'short_password': 'Password must contain at least 6 characters',
    'create_account': 'Create Account',
    'verify_account': 'Login',
    'firebase_missing': 'Firebase is not initialized. Please add the Firebase configuration first.',
    'signup_success': 'Account created. A verification email has been sent. Please verify your email before logging in.',
    'email_unverified': 'Please verify your email first. A new verification email has been sent.',
    'login_success': 'Login successful. Welcome to SHAMTUR SCAN.',
    'activation_message': 'Login successful.',
    'email_exists': 'This email address is already registered.',
    'bad_email': 'The email address is invalid.',
    'weak_password': 'Password is too weak. Use at least 6 characters.',
    'wrong_credentials': 'Incorrect email address or password.',
    'too_many': 'Too many attempts. Please try again later.',
    'network_error': 'Network connection failed. Check your connection and try again.',
    'operation_disabled': 'Email sign-in is not enabled in Firebase settings.',
    'unexpected_error': 'Unexpected error',
    'signup_note': 'Create an account using your email address, then verify your email before logging in.',
    'login_note': 'App access is free after email verification.',
  },

  'tr': {
    'welcome_desc': 'Profesyonel araç kontrol ve arıza tespit sistemi',
    'feature_dtc': 'Araç arıza teşhisi',
    'feature_live': 'Canlı motor verileri',
    'feature_battery': 'Elektrikli ve hibrit batarya kontrolü',
    'feature_service': 'Bakım ve servis fonksiyonları',
    'login': 'Giriş Yap',
    'signup': 'Yeni Hesap Oluştur',
    'activate': 'Hesaba Giriş',
    'trial': '24 Saat Ücretsiz Deneme',
    'trial_title': 'Ücretsiz Deneme',
    'trial_message': '24 saatlik ücretsiz deneme şu anda kullanılamıyor.',
    'ok': 'Tamam',
    'trial_once': 'E-postanızı doğruladıktan sonra uygulamayı ücretsiz kullanabilirsiniz',
    'language': 'Dil',
    'settings': 'Ayarlar',
    'connection_settings': 'Bağlantı Ayarları',
    'select_connection': 'Bağlantı yöntemini seçin',
    'connection_desc': 'Teşhis arayüzünün uygulamaya nasıl bağlanacağını seçin.',
    'bluetooth_desc': 'Kablosuz Bluetooth cihazları',
    'usb_desc': 'USB teşhis arayüzleri',
    'wifi_desc': 'Wi-Fi teşhis arayüzleri',
    'device_status': 'Cihaz Durumu',
    'selected_method': 'Seçilen yöntem',
    'connected': 'Bağlı',
    'not_connected': 'Bağlı değil',
    'application_info': 'Uygulama Bilgileri',
    'application': 'Uygulama',
    'version': 'Sürüm',
    'platform': 'Platform',
    'android_only': 'Yalnızca Android',
    'connection_notice': 'Bağlantı yöntemleri şu anda yalnızca seçim amaçlıdır. Cihaz keşfi, eşleştirme ve veri iletişimi için uyumlu sürücüler ve protokoller gerekir.',
    'vehicle': 'Araç',
    'not_selected': 'Seçilmedi',
    'vin': 'Şasi Numarası (VIN)',
    'not_available': 'Mevcut değil',
    'mileage': 'Kilometre',
    'connection': 'Teşhis Bağlantısı',
    'connection_method': 'Bağlantı yöntemi',
    'device_connected': 'Cihaz bağlı',
    'device_not_connected': 'Cihaz bağlı değil',
    'scanner': 'Arıza Kodu Tarayıcı',
    'ready': 'TEŞHİSE HAZIR',
    'scanner_desc': 'Gerçek araç arıza kodlarını okumak için uyumlu bir OBD2 / VCI cihazı ve çalışan bir iletişim sürücüsü gereklidir.',
    'scan_vehicle': 'ARACI TARA',
    'scan_unavailable': 'Tarama kullanılamıyor • Etkin sürücü yok',
    'fault_codes': 'TEŞHİS ARIZA KODLARI',
    'no_data': 'TEŞHİS VERİSİ YOK',
    'no_codes': 'Herhangi bir arıza kodu alınmadı. Başarılı bir araç taramasından sonra gerçek sonuçlar burada görünecektir.',
    'development_notice': 'GELİŞTİRME MODU: Bu ekran henüz gerçek bir araçla iletişim kurmuyor. Arıza kodları oluşturulmaz veya silinmez.',
    'vehicle_info': 'ARAÇ BİLGİLERİ',
    'diagnostic_connection': 'TEŞHİS BAĞLANTISI',
    'professional_system': 'PROFESYONEL TEŞHİS SİSTEMİ',
    'vehicle_not_selected': 'Araç: Seçilmedi',
    'obd_connected': 'OBD2 / VCI: Bağlı',
    'obd_not_connected': 'OBD2 / VCI: Bağlı değil',
    'connection_selection_notice': 'Bağlantı yöntemi seçilebilir. Gerçek cihaz iletişimi henüz etkin değil.',
    'modules': 'TEŞHİS VE PROGRAMLAMA MODÜLLERİ',
    'open_module': 'Modülü Aç',
    'dtc': 'DTC Arıza Teşhisi',
    'live': 'Canlı Veriler',
    'ev': 'Elektrikli / Hibrit Batarya',
    'ecu': 'ECU Programlama',
    'abs': 'ABS / ESP',
    'airbag': 'Hava Yastığı',
    'bcm': 'BCM',
    'tcu': 'TCU',
    'key': 'Anahtar Programlama',
    'service': 'Servis Fonksiyonları',
    'reports': 'Teşhis Raporları',
    'history': 'Geçmiş',
    'under_development': 'Bu modül geliştirme aşamasındadır. Gerçek araç fonksiyonları henüz etkin değildir.',
    'email': 'E-posta Adresi',
    'password': 'Şifre',
    'email_hint': 'example@email.com',
    'password_hint': 'Şifrenizi girin',
    'enter_email': 'Lütfen e-posta adresinizi girin',
    'invalid_email': 'Lütfen geçerli bir e-posta adresi girin',
    'enter_password': 'Lütfen şifrenizi girin',
    'short_password': 'Şifre en az 6 karakterden oluşmalıdır',
    'create_account': 'Hesap Oluştur',
    'verify_account': 'Giriş Yap',
    'firebase_missing': 'Firebase başlatılmadı. Önce Firebase yapılandırmasını ekleyin.',
    'signup_success': 'Hesap oluşturuldu. E-posta doğrulama mesajı gönderildi. Giriş yapmadan önce e-postanızı doğrulayın.',
    'email_unverified': 'Önce e-posta adresinizi doğrulayın. Yeni bir doğrulama e-postası gönderildi.',
    'login_success': 'Giriş başarılı. SHAMTUR SCAN uygulamasına hoş geldiniz.',
    'activation_message': 'Giriş başarılı.',
    'email_exists': 'Bu e-posta adresi zaten kayıtlı.',
    'bad_email': 'E-posta adresi geçersiz.',
    'weak_password': 'Şifre çok zayıf. En az 6 karakter kullanın.',
    'wrong_credentials': 'E-posta adresi veya şifre yanlış.',
    'too_many': 'Çok fazla deneme yapıldı. Daha sonra tekrar deneyin.',
    'network_error': 'İnternet bağlantısı kurulamadı. Bağlantınızı kontrol edip tekrar deneyin.',
    'operation_disabled': 'Firebase ayarlarında e-posta ile giriş etkin değil.',
    'unexpected_error': 'Beklenmeyen hata',
    'signup_note': 'E-posta adresinizle bir hesap oluşturun ve giriş yapmadan önce e-postanızı doğrulayın.',
    'login_note': 'E-posta doğrulamasından sonra uygulamaya erişim ücretsizdir.',
  },
};

String tr(BuildContext context, String key) {
  final language = Localizations.localeOf(context).languageCode;
  return translations[language]?[key] ??
      translations['en']![key] ??
      key;
}

// LANGUAGE SELECTOR

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          const Icon(Icons.language, color: cyanColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tr(context, 'language'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          DropdownButton<String>(
            value: current,
            dropdownColor: panelColor,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: 'ar', child: Text('العربية')),
              DropdownMenuItem(value: 'en', child: Text('English')),
              DropdownMenuItem(value: 'tr', child: Text('Türkçe')),
            ],
            onChanged: (value) {
              if (value != null) changeLanguage(value);
            },
          ),
        ],
      ),
    );
  }
}

// APPLICATION

class ShamturScanApp extends StatelessWidget {
  const ShamturScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, locale, _) {
        return MaterialApp(
          title: 'SHAMTUR SCAN PROFESSIONAL',
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
            Locale('tr'),
          ],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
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
      },
    );
  }
}

// WELCOME SCREEN

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void openPage(BuildContext context, String mode) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AccessPage(mode: mode),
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
                const Icon(Icons.car_repair, color: cyanColor, size: 76),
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
                Text(
                  tr(context, 'welcome_desc'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: mutedColor),
                ),
                const SizedBox(height: 20),
                const LanguageSelector(),
                const SizedBox(height: 22),
                _feature(context, Icons.car_repair, 'feature_dtc'),
                _feature(context, Icons.monitor_heart, 'feature_live'),
                _feature(context, Icons.battery_charging_full, 'feature_battery'),
                _feature(context, Icons.build, 'feature_service'),
                const SizedBox(height: 28),
                _wideButton(
                  tr(context, 'login'),
                  () => openPage(context, 'login'),
                ),
                const SizedBox(height: 10),
                _wideButton(
                  tr(context, 'signup'),
                  () => openPage(context, 'signup'),
                  outlined: true,
                ),
                const SizedBox(height: 10),
                _wideButton(
                  tr(context, 'activate'),
                  () => openPage(context, 'activate'),
                  outlined: true,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonal(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: Text(tr(context, 'trial_title')),
                          content: Text(tr(context, 'trial_message')),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text(tr(context, 'ok')),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Text(tr(context, 'trial')),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  tr(context, 'trial_once'),
                  style: const TextStyle(color: mutedColor, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _feature(BuildContext context, IconData icon, String key) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: cyanColor, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tr(context, key),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _wideButton(String text, VoidCallback onPressed,
      {bool outlined = false}) {
    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton(onPressed: onPressed, child: Text(text))
          : FilledButton(onPressed: onPressed, child: Text(text)),
    );
  }
}

// ACCESS PAGE

class AccessPage extends StatefulWidget {
  const AccessPage({super.key, required this.mode});

  final String mode;

  @override
  State<AccessPage> createState() => _AccessPageState();
}

class _AccessPageState extends State<AccessPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;
  bool _isLoading = false;

  String get _titleKey {
    if (widget.mode == 'login') return 'login';
    if (widget.mode == 'signup') return 'signup';
    return 'activate';
  }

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

  // إنشاء ملف المستخدم في Firestore أو تحديث لغته فقط.
  Future<void> _saveUserProfile(User user) async {
    final userRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    final userDoc = await userRef.get();
    final language = appLocale.value.languageCode;

    if (!userDoc.exists) {
      await userRef.set({
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
        'language': language,
      });
    } else {
      await userRef.update({
        'language': language,
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!firebaseInitialized) {
      _showMessage(tr(context, 'firebase_missing'));
      return;
    }

    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      if (widget.mode == 'signup') {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        final newUser = credential.user;

        if (newUser != null) {
          await newUser.sendEmailVerification();
        }

        await FirebaseAuth.instance.signOut();

        _showMessage(tr(context, 'signup_success'));
      } else {
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        final initialUser = credential.user;
        await initialUser?.reload();

        // نعيد جلب المستخدم بعد reload للحصول على حالة التحقق المحدثة.
        final user = FirebaseAuth.instance.currentUser;

        if (user == null) {
          _showMessage(tr(context, 'wrong_credentials'));
          return;
        }

        if (!user.emailVerified) {
          await user.sendEmailVerification();
          await FirebaseAuth.instance.signOut();

          _showMessage(tr(context, 'email_unverified'));
          return;
        }

        // تحديث رمز الدخول لضمان أحدث بيانات التحقق من البريد.
        await user.getIdToken(true);

        // حفظ ملف المستخدم في Firestore.
        await _saveUserProfile(user);

        if (!mounted) return;

        _showMessage(tr(context, 'login_success'));

        // فتح الصفحة الرئيسية بعد نجاح تسجيل الدخول والحفظ.
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (error) {
      final messages = {
        'email-already-in-use': 'email_exists',
        'invalid-email': 'bad_email',
        'weak-password': 'weak_password',
        'user-not-found': 'wrong_credentials',
        'wrong-password': 'wrong_credentials',
        'invalid-credential': 'wrong_credentials',
        'too-many-requests': 'too_many',
        'network-request-failed': 'network_error',
        'operation-not-allowed': 'operation_disabled',
      };

      final key = messages[error.code];

      _showMessage(
        key != null
            ? tr(context, key)
            : '${tr(context, 'unexpected_error')}: ${error.message ?? error.code}',
      );
    } on FirebaseException catch (error) {
      _showMessage(
        '${tr(context, 'unexpected_error')}: ${error.message ?? error.code}',
      );
    } catch (error) {
      _showMessage('${tr(context, 'unexpected_error')}: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSignup = widget.mode == 'signup';

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, _titleKey))),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_outline, color: cyanColor, size: 58),
                const SizedBox(height: 20),
                Text(
                  tr(context, _titleKey),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: cyanColor,
                  ),
                ),
                const SizedBox(height: 28),
                Text(tr(context, 'email')),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  autocorrect: false,
                  decoration: InputDecoration(
                    hintText: tr(context, 'email_hint'),
                    prefixIcon: const Icon(Icons.email_outlined),
                    filled: true,
                    fillColor: panelColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return tr(context, 'enter_email');
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(email)) {
                      return tr(context, 'invalid_email');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Text(tr(context, 'password')),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _hidePassword,
                  decoration: InputDecoration(
                    hintText: tr(context, 'password_hint'),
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
                      return tr(context, 'enter_password');
                    }
                    if (value.length < 6) {
                      return tr(context, 'short_password');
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
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            tr(
                              context,
                              isSignup
                                  ? 'create_account'
                                  : widget.mode == 'login'
                                      ? 'login'
                                      : 'verify_account',
                            ),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  tr(context, isSignup ? 'signup_note' : 'login_note'),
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

  static const modules = <({String key, IconData icon})>[
    (key: 'dtc', icon: Icons.car_repair),
    (key: 'live', icon: Icons.monitor_heart),
    (key: 'ev', icon: Icons.battery_charging_full),
    (key: 'ecu', icon: Icons.memory),
    (key: 'abs', icon: Icons.speed),
    (key: 'airbag', icon: Icons.air),
    (key: 'bcm', icon: Icons.electrical_services),
    (key: 'tcu', icon: Icons.settings),
    (key: 'key', icon: Icons.key),
    (key: 'service', icon: Icons.build),
    (key: 'reports', icon: Icons.description),
    (key: 'history', icon: Icons.history),
  ];

  void openModule(BuildContext context, String key) {
    if (key == 'dtc') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const DtcDiagnosticsScreen()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlaceholderScreen(titleKey: key),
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
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.4),
        ),
        actions: [
          IconButton(
            tooltip: tr(context, 'settings'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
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
                border: Border.all(color: cyanColor.withOpacity(0.65)),
                gradient: const LinearGradient(
                  colors: [Color(0xFF142B49), Color(0xFF17112F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(context, 'professional_system'),
                    style: const TextStyle(
                      color: Color(0xFF62E8FF),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${tr(context, 'vehicle')}: ${tr(context, 'not_selected')}',
                    style: const TextStyle(fontSize: 16),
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
                              tr(context, connected
                                  ? 'obd_connected'
                                  : 'obd_not_connected'),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr(context, 'connection_selection_notice'),
                    style: const TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              tr(context, 'modules'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: modules.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.28,
              ),
              itemBuilder: (context, index) {
                final module = modules[index];

                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => openModule(context, module.key),
                  child: Container(
                    decoration: BoxDecoration(
                      color: panelColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: purpleColor.withOpacity(0.7)),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(module.icon, color: cyanColor, size: 30),
                        const SizedBox(height: 10),
                        Text(
                          tr(context, module.key),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          tr(context, 'open_module'),
                          style: const TextStyle(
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
      appBar: AppBar(title: Text(tr(context, 'settings').toUpperCase())),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const LanguageSelector(),
            const SizedBox(height: 22),
            _sectionHeader(Icons.settings, tr(context, 'connection_settings')),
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
                  Text(
                    tr(context, 'select_connection'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(context, 'connection_desc'),
                    style: const TextStyle(color: mutedColor, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<String>(
                    valueListenable: connectionType,
                    builder: (context, selected, _) {
                      return Column(
                        children: methods.map((method) {
                          final name = method.$1;
                          final icon = method.$2;
                          final descriptionKey = name == 'Bluetooth'
                              ? 'bluetooth_desc'
                              : name == 'USB'
                                  ? 'usb_desc'
                                  : 'wifi_desc';

                          return RadioListTile<String>(
                            value: name,
                            groupValue: selected,
                            activeColor: cyanColor,
                            secondary: Icon(icon, color: cyanColor),
                            title: Text(name),
                            subtitle: Text(
                              tr(context, descriptionKey),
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
            _sectionHeader(Icons.devices, tr(context, 'device_status')),
            const SizedBox(height: 12),
            _infoPanel(
              children: [
                ValueListenableBuilder<String>(
                  valueListenable: connectionType,
                  builder: (context, method, _) => _InfoRow(
                    icon: Icons.settings_input_component,
                    label: tr(context, 'selected_method'),
                    value: method,
                  ),
                ),
                const Divider(color: Colors.white12),
                ValueListenableBuilder<bool>(
                  valueListenable: deviceConnected,
                  builder: (context, connected, _) => _InfoRow(
                    icon: Icons.circle,
                    label: tr(context, 'device_status'),
                    value: tr(context, connected ? 'connected' : 'not_connected'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _notice(tr(context, 'connection_notice')),
            const SizedBox(height: 22),
            _sectionHeader(Icons.info_outline, tr(context, 'application_info')),
            const SizedBox(height: 12),
            _infoPanel(
              children: [
                _InfoRow(
                  icon: Icons.apps,
                  label: tr(context, 'application'),
                  value: 'SHAMTUR SCAN',
                ),
                const Divider(color: Colors.white12),
                _InfoRow(
                  icon: Icons.verified,
                  label: tr(context, 'version'),
                  value: '1.0.0',
                ),
                const Divider(color: Colors.white12),
                _InfoRow(
                  icon: Icons.language,
                  label: tr(context, 'platform'),
                  value: tr(context, 'android_only'),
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
        title: Text(
          tr(context, 'dtc').toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionHeader(Icons.car_repair, tr(context, 'vehicle_info')),
            const SizedBox(height: 12),
            _infoPanel(
              children: [
                _InfoRow(
                  icon: Icons.directions_car,
                  label: tr(context, 'vehicle'),
                  value: tr(context, 'not_selected'),
                ),
                const Divider(color: Colors.white12),
                _InfoRow(
                  icon: Icons.confirmation_number,
                  label: tr(context, 'vin'),
                  value: tr(context, 'not_available'),
                ),
                const Divider(color: Colors.white12),
                _InfoRow(
                  icon: Icons.speed,
                  label: tr(context, 'mileage'),
                  value: tr(context, 'not_available'),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _sectionHeader(Icons.bluetooth, tr(context, 'diagnostic_connection')),
            const SizedBox(height: 12),
            _infoPanel(
              children: [
                ValueListenableBuilder<String>(
                  valueListenable: connectionType,
                  builder: (context, method, _) => _InfoRow(
                    icon: method == 'Bluetooth'
                        ? Icons.bluetooth
                        : method == 'USB'
                            ? Icons.usb
                            : Icons.wifi,
                    label: tr(context, 'connection_method'),
                    value: method,
                  ),
                ),
                const Divider(color: Colors.white12),
                ValueListenableBuilder<bool>(
                  valueListenable: deviceConnected,
                  builder: (context, connected, _) => Row(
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
                          tr(context, connected
                              ? 'device_connected'
                              : 'device_not_connected'),
                          style: TextStyle(
                            color: connected
                                ? Colors.greenAccent
                                : Colors.orangeAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _sectionHeader(Icons.document_scanner, tr(context, 'scanner')),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: panelColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: purpleColor.withOpacity(0.65)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.manage_search, color: cyanColor, size: 54),
                  const SizedBox(height: 12),
                  Text(
                    tr(context, 'ready'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(context, 'scanner_desc'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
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
                      label: Text(tr(context, 'scan_vehicle')),
                      style: FilledButton.styleFrom(
                        backgroundColor: cyanColor,
                        foregroundColor: bgColor,
                        disabledBackgroundColor: Colors.blueGrey,
                        disabledForegroundColor: Colors.white60,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr(context, 'scan_unavailable'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _sectionHeader(Icons.error_outline, tr(context, 'fault_codes')),
            const SizedBox(height: 12),
            _infoPanel(
              children: [
                const Icon(Icons.inbox_outlined, color: mutedColor, size: 42),
                const SizedBox(height: 12),
                Text(
                  tr(context, 'no_data'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr(context, 'no_codes'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _notice(tr(context, 'development_notice')),
          ],
        ),
      ),
    );
  }
}

// REUSABLE UI

Widget _sectionHeader(IconData icon, String title) {
  return Row(
    children: [
      Icon(icon, color: cyanColor, size: 21),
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
    child: Column(children: children),
  );
}

Widget _notice(String message) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFF302719),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.orange.withOpacity(0.5)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, color: Colors.orangeAccent),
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
        Icon(icon, color: cyanColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: mutedColor, fontSize: 13),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// OTHER MODULES

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.titleKey});

  final String titleKey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, titleKey))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.construction, color: cyanColor, size: 48),
              const SizedBox(height: 16),
              Text(
                tr(context, titleKey),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr(context, 'under_development'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: mutedColor, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
