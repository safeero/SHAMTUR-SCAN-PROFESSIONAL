import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

bool firebaseInitialized = false;

const String shamturApiBaseUrl =
    'https://shamtur-scan-api.bakri-allababidi.workers.dev';

const Color bgColor = Color(0xFF080D1B);
const Color panelColor = Color(0xFF111D32);
const Color cyanColor = Color(0xFF35DFFF);
const Color purpleColor = Color(0xFF7566D9);
const Color mutedColor = Color(0xFF9BAAC2);

final ValueNotifier<String> connectionType =
    ValueNotifier<String>('Bluetooth');
final ValueNotifier<bool> deviceConnected = ValueNotifier<bool>(false);
final ValueNotifier<Locale> appLocale =
    ValueNotifier<Locale>(const Locale('ar'));

Future<void> changeLanguage(String languageCode) async {
  if (!['ar', 'en', 'tr'].contains(languageCode)) return;
  appLocale.value = Locale(languageCode);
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

// -----------------------------------------------------------------------------
// CLOUD WORKER API
// -----------------------------------------------------------------------------

class ShamturApiException implements Exception {
  const ShamturApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ShamturApi {
  ShamturApi._();

  static Future<Map<String, dynamic>> _request({
    required String path,
    required User user,
    String method = 'GET',
    Map<String, dynamic>? body,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);

    try {
      final token = await user.getIdToken(true);
      if (token == null || token.isEmpty) {
        throw const ShamturApiException('تعذر الحصول على رمز تسجيل الدخول. أعد تسجيل الدخول.');
      }

      final uri = Uri.parse('$shamturApiBaseUrl$path');
      final HttpClientRequest request = method == 'POST'
          ? await client.postUrl(uri)
          : await client.getUrl(uri);

      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(body));
      }

      final response = await request.close().timeout(
            const Duration(seconds: 30),
          );
      final responseText = await response.transform(utf8.decoder).join();

      Map<String, dynamic> decoded;
      try {
        final value = jsonDecode(responseText);
        if (value is! Map) {
          throw const FormatException('Invalid API response');
        }
        decoded = Map<String, dynamic>.from(value);
      } catch (_) {
        throw ShamturApiException(
          'وصل رد غير مفهوم من الخادم (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300 ||
          decoded['ok'] == false) {
        throw ShamturApiException(
          (decoded['error'] ?? 'تعذر تنفيذ الطلب.').toString(),
          statusCode: response.statusCode,
        );
      }

      return decoded;
    } on ShamturApiException {
      rethrow;
    } on SocketException {
      throw const ShamturApiException(
        'تعذر الاتصال بالإنترنت أو بخدمة الاشتراكات. تحقق من اتصالك وحاول مجدداً.',
      );
    } on HttpException {
      throw const ShamturApiException('تعذر الاتصال بخدمة الاشتراكات حالياً.');
    } on FormatException {
      throw const ShamturApiException('تعذر قراءة رد خدمة الاشتراكات.');
    } catch (error) {
      throw ShamturApiException('حدث خطأ أثناء الاتصال بالخدمة: $error');
    } finally {
      client.close(force: true);
    }
  }

  static Future<Map<String, dynamic>?> getSubscription(User user) async {
    final data = await _request(
      path: '/api/subscription',
      user: user,
    );
    final subscription = data['subscription'];
    if (subscription == null) return null;
    if (subscription is! Map) {
      throw const ShamturApiException('بيانات الاشتراك المستلمة غير صحيحة.');
    }
    return Map<String, dynamic>.from(subscription);
  }

  static Future<Map<String, dynamic>> activateCode(
    User user,
    String code,
  ) {
    return _request(
      path: '/api/activate',
      user: user,
      method: 'POST',
      body: {'code': code.trim()},
    );
  }

  static Future<List<Map<String, dynamic>>> getPrices(User user) async {
    final data = await _request(
      path: '/api/prices',
      user: user,
    );
    final rawPrices = data['prices'];
    if (rawPrices is! List) {
      throw const ShamturApiException('قائمة أسعار الاشتراكات غير صحيحة.');
    }
    return rawPrices
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  static Future<Map<String, dynamic>> getPaymentInfo(User user) {
    return _request(path: '/api/payment-info', user: user);
  }

  static Future<Map<String, dynamic>> createPaymentRequest({
    required User user,
    required String plan,
    required String customerWhatsapp,
  }) {
    return _request(
      path: '/api/payment-requests',
      user: user,
      method: 'POST',
      body: {
        'plan': plan,
        'customer_whatsapp': customerWhatsapp,
      },
    );
  }

  static Future<List<Map<String, dynamic>>> getMyPaymentRequests(User user) async {
    final data = await _request(
      path: '/api/my/payment-requests',
      user: user,
    );
    final rawRequests = data['requests'];
    if (rawRequests is! List) {
      throw const ShamturApiException('قائمة طلبات الدفع غير صحيحة.');
    }
    return rawRequests
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }
}

bool isSubscriptionActive(Map<String, dynamic>? subscription) {
  if (subscription == null) return false;
  if (subscription['status']?.toString() != 'active') return false;

  final lifetime = subscription['is_lifetime'] == true ||
      subscription['is_lifetime'] == 1 ||
      subscription['is_lifetime'] == '1';
  if (lifetime) return true;

  final expiresAt = subscription['expires_at'];
  if (expiresAt is! num) return false;
  return expiresAt.toInt() >
      DateTime.now().millisecondsSinceEpoch ~/ 1000;
}

String formatSubscriptionDate(dynamic seconds) {
  if (seconds is! num || seconds <= 0) return '—';
  final date = DateTime.fromMillisecondsSinceEpoch(
    seconds.toInt() * 1000,
  ).toLocal();
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

// -----------------------------------------------------------------------------
// TRANSLATIONS
// -----------------------------------------------------------------------------

const Map<String, Map<String, String>> translations = {
  'ar': {
    'welcome_desc': 'نظام احترافي لفحص وتشخيص السيارات',
    'feature_dtc': 'تشخيص أعطال السيارات',
    'feature_live': 'عرض بيانات المحرك الحية',
    'feature_battery': 'فحص بطاريات السيارات الهجينة',
    'feature_service': 'وظائف الصيانة والخدمة',
    'login': 'تسجيل الدخول',
    'signup': 'إنشاء حساب جديد',
    'activate': 'تفعيل / تجديد الاشتراك',
    'trial': 'تجربة مجانية لمدة 24 ساعة',
    'trial_title': 'التجربة المجانية',
    'trial_message': 'التجربة المجانية لمدة 24 ساعة غير متاحة حالياً.',
    'ok': 'حسنًا',
    'trial_once': 'يمكنك استخدام التطبيق بعد تأكيد بريدك الإلكتروني وتفعيل الاشتراك',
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
    'activation_message': 'أدخل كود التفعيل الخاص بك لإكمال الاشتراك.',
    'email_exists': 'هذا البريد الإلكتروني مسجل مسبقاً.',
    'bad_email': 'صيغة البريد الإلكتروني غير صحيحة.',
    'weak_password': 'كلمة المرور ضعيفة. استخدم 6 أحرف على الأقل.',
    'wrong_credentials': 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    'too_many': 'محاولات كثيرة. حاول مرة أخرى لاحقاً.',
    'network_error': 'تعذر الاتصال بالإنترنت. تحقق من الاتصال وحاول مجدداً.',
    'operation_disabled': 'تسجيل الدخول بالبريد غير مفعّل في إعدادات Firebase.',
    'unexpected_error': 'حدث خطأ غير متوقع',
    'signup_note': 'أنشئ حساباً باستخدام بريدك الإلكتروني، ثم أكّد البريد قبل تسجيل الدخول.',
    'login_note': 'يجب تأكيد البريد الإلكتروني ووجود اشتراك فعال للدخول إلى التطبيق.',
    'forgot_password': 'نسيت كلمة المرور؟',
    'reset_sent': 'أرسلنا رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني.',
    'subscription_title': 'اشتراكي',
    'subscription_required': 'يلزم تفعيل اشتراك لاستخدام التطبيق.',
    'prices_title': 'أسعار الاشتراكات',
    'prices_loading': 'جارٍ تحميل الأسعار...',
    'prices_unavailable': 'تعذر تحميل الأسعار حالياً. حاول تحديثها.',
    'price_not_set': 'لم يُحدد السعر بعد',
    'pricing_note': 'الأسعار للاطلاع فقط. تفعيل الاشتراك يتم باستخدام كود من الإدارة.',
    'plan_monthly': 'شهر واحد',
    'plan_quarterly': '3 أشهر',
    'plan_semiannual': '6 أشهر',
    'plan_annual': 'سنة واحدة',
    'plan_lifetime': 'اشتراك دائم',
    'refresh_prices': 'تحديث الأسعار',
    'subscription_active': 'الاشتراك فعال',
    'subscription_expired': 'الاشتراك منتهي',
    'subscription_paused': 'الاشتراك موقوف مؤقتاً',
    'subscription_missing': 'لا يوجد اشتراك لهذا الحساب بعد.',
    'plan_name': 'نوع الاشتراك',
    'start_date': 'تاريخ البداية',
    'end_date': 'تاريخ الانتهاء',
    'lifetime': 'دائم',
    'activation_code': 'كود التفعيل',
    'activation_hint': 'أدخل الكود الذي استلمته من الإدارة',
    'activate_now': 'تفعيل الاشتراك',
    'refresh_subscription': 'تحديث حالة الاشتراك',
    'continue_app': 'متابعة إلى التطبيق',
    'logout': 'تسجيل الخروج',
    'code_required': 'يرجى إدخال كود التفعيل',
    'activation_success': 'تم تفعيل الاشتراك بنجاح.',
    'subscription_loaded': 'تم تحديث بيانات الاشتراك.',
    'subscription_network_error': 'تعذر الوصول إلى خدمة الاشتراكات. حاول مرة أخرى.',
    'subscription_paused_contact': 'اشتراكك موقوف من الإدارة. يرجى التواصل مع الإدارة.',
    'subscription_not_active': 'لا يمكن الدخول قبل تفعيل اشتراك صالح.',
    'signed_out': 'تم تسجيل الخروج.',
    'bank_transfer': 'التحويل البنكي',
    'bank_transfer_desc': 'أنشئ طلب دفع، ثم حوّل المبلغ وأرسل إيصال التحويل عبر WhatsApp.',
    'bank_details': 'بيانات الحساب البنكي',
    'bank_name': 'اسم البنك',
    'account_holder': 'اسم صاحب الحساب',
    'iban': 'رقم IBAN',
    'copy_iban': 'نسخ رقم IBAN',
    'iban_copied': 'تم نسخ رقم IBAN.',
    'choose_plan': 'اختر الباقة',
    'your_whatsapp': 'رقم WhatsApp الخاص بك',
    'your_whatsapp_hint': 'مثال: 905XXXXXXXXX',
    'create_payment_request': 'إنشاء طلب تحويل بنكي',
    'payment_request_created': 'تم إنشاء طلب الدفع. حوّل المبلغ ثم أرسل الإيصال عبر WhatsApp.',
    'payment_request_existing': 'لديك طلب دفع مفتوح لهذه الباقة بالفعل.',
    'payment_request_id': 'رقم الطلب',
    'amount_due': 'المبلغ المطلوب',
    'open_whatsapp': 'إرسال تفاصيل الطلب عبر WhatsApp',
    'attach_receipt_note': 'بعد فتح WhatsApp، أرفق صورة إيصال التحويل يدوياً ثم أرسل الرسالة.',
    'bank_not_configured': 'بيانات التحويل البنكي غير مكتملة حالياً. يرجى التواصل مع الإدارة.',
    'payment_history': 'طلبات الدفع السابقة',
    'payment_pending': 'بانتظار مراجعة التحويل',
    'payment_approved': 'تم تأكيد الدفع',
    'payment_rejected': 'تم رفض الطلب',
    'payment_status': 'حالة الطلب',
    'payment_created_at': 'تاريخ الطلب',
    'no_payment_requests': 'لا توجد طلبات دفع حتى الآن.',
    'customer_whatsapp_required': 'أدخل رقم WhatsApp مع رمز الدولة.',
    'whatsapp_launch_failed': 'تعذر فتح WhatsApp. انسخ رقم الإدارة وحاول من تطبيق WhatsApp.',
    'payment_refresh': 'تحديث الطلبات',
    'payment_instructions': 'تعليمات التحويل',
    'payment_note': 'لا ترسل الإيصال قبل تنفيذ التحويل. لا يتم تفعيل الاشتراك إلا بعد مراجعة الإدارة والتأكد من وصول المبلغ فعلياً.',
    'open_payment_screen': 'الدفع عن طريق التحويل البنكي',
    'admin_whatsapp': 'WhatsApp الإدارة',
  },
  'en': {
    'welcome_desc': 'Professional vehicle inspection and diagnostic system',
    'feature_dtc': 'Vehicle fault diagnostics',
    'feature_live': 'Live engine data',
    'feature_battery': 'EV and hybrid battery inspection',
    'feature_service': 'Maintenance and service functions',
    'login': 'Login',
    'signup': 'Create New Account',
    'activate': 'Activate / Renew Subscription',
    'trial': '24-Hour Free Trial',
    'trial_title': 'Free Trial',
    'trial_message': 'The 24-hour free trial is not currently available.',
    'ok': 'OK',
    'trial_once': 'Verify your email and activate a subscription to use the app',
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
    'activation_message': 'Enter your activation code to complete your subscription.',
    'email_exists': 'This email address is already registered.',
    'bad_email': 'The email address is invalid.',
    'weak_password': 'Password is too weak. Use at least 6 characters.',
    'wrong_credentials': 'Incorrect email address or password.',
    'too_many': 'Too many attempts. Please try again later.',
    'network_error': 'Network connection failed. Check your connection and try again.',
    'operation_disabled': 'Email sign-in is not enabled in Firebase settings.',
    'unexpected_error': 'Unexpected error',
    'signup_note': 'Create an account using your email address, then verify your email before logging in.',
    'login_note': 'Verify your email and activate a valid subscription to enter the app.',
    'forgot_password': 'Forgot password?',
    'reset_sent': 'A password reset link has been sent to your email.',
    'subscription_title': 'My Subscription',
    'subscription_required': 'An active subscription is required to use the app.',
    'prices_title': 'Subscription Prices',
    'prices_loading': 'Loading prices...',
    'prices_unavailable': 'Prices are unavailable right now. Please refresh.',
    'price_not_set': 'Price not set yet',
    'pricing_note': 'Prices are displayed for reference. Activation requires a code from the administrator.',
    'plan_monthly': '1 month',
    'plan_quarterly': '3 months',
    'plan_semiannual': '6 months',
    'plan_annual': '1 year',
    'plan_lifetime': 'Lifetime subscription',
    'refresh_prices': 'Refresh prices',
    'subscription_active': 'Subscription active',
    'subscription_expired': 'Subscription expired',
    'subscription_paused': 'Subscription paused',
    'subscription_missing': 'This account does not have a subscription yet.',
    'plan_name': 'Plan',
    'start_date': 'Start date',
    'end_date': 'Expiry date',
    'lifetime': 'Lifetime',
    'activation_code': 'Activation code',
    'activation_hint': 'Enter the code provided by the administrator',
    'activate_now': 'Activate subscription',
    'refresh_subscription': 'Refresh subscription status',
    'continue_app': 'Continue to app',
    'logout': 'Sign out',
    'code_required': 'Please enter an activation code',
    'activation_success': 'Subscription activated successfully.',
    'subscription_loaded': 'Subscription details updated.',
    'subscription_network_error': 'Could not reach the subscription service. Try again.',
    'subscription_paused_contact': 'Your subscription is paused by the administrator. Please contact support.',
    'subscription_not_active': 'A valid subscription is required before entering the app.',
    'signed_out': 'You have been signed out.',
    'bank_transfer': 'Bank transfer',
    'bank_transfer_desc': 'Create a payment request, transfer the amount, then send the receipt via WhatsApp.',
    'bank_details': 'Bank account details',
    'bank_name': 'Bank name',
    'account_holder': 'Account holder',
    'iban': 'IBAN',
    'copy_iban': 'Copy IBAN',
    'iban_copied': 'IBAN copied.',
    'choose_plan': 'Choose a plan',
    'your_whatsapp': 'Your WhatsApp number',
    'your_whatsapp_hint': 'Example: 905XXXXXXXXX',
    'create_payment_request': 'Create bank transfer request',
    'payment_request_created': 'Payment request created. Transfer the amount, then send the receipt via WhatsApp.',
    'payment_request_existing': 'You already have an open payment request for this plan.',
    'payment_request_id': 'Request ID',
    'amount_due': 'Amount due',
    'open_whatsapp': 'Send request details via WhatsApp',
    'attach_receipt_note': 'When WhatsApp opens, attach your transfer receipt image manually and send the message.',
    'bank_not_configured': 'Bank transfer details are not fully configured. Please contact the administrator.',
    'payment_history': 'Previous payment requests',
    'payment_pending': 'Awaiting transfer review',
    'payment_approved': 'Payment approved',
    'payment_rejected': 'Request rejected',
    'payment_status': 'Request status',
    'payment_created_at': 'Request date',
    'no_payment_requests': 'There are no payment requests yet.',
    'customer_whatsapp_required': 'Enter your WhatsApp number with country code.',
    'whatsapp_launch_failed': 'Could not open WhatsApp. Copy the admin number and try WhatsApp manually.',
    'payment_refresh': 'Refresh requests',
    'payment_instructions': 'Transfer instructions',
    'payment_note': 'Do not send a receipt before making the transfer. Subscription activation happens only after the administrator verifies the funds in the bank account.',
    'open_payment_screen': 'Pay by bank transfer',
    'admin_whatsapp': 'Admin WhatsApp',
  },
  'tr': {
    'welcome_desc': 'Profesyonel araç kontrol ve arıza tespit sistemi',
    'feature_dtc': 'Araç arıza teşhisi',
    'feature_live': 'Canlı motor verileri',
    'feature_battery': 'Elektrikli ve hibrit batarya kontrolü',
    'feature_service': 'Bakım ve servis fonksiyonları',
    'login': 'Giriş Yap',
    'signup': 'Yeni Hesap Oluştur',
    'activate': 'Aboneliği Etkinleştir / Yenile',
    'trial': '24 Saat Ücretsiz Deneme',
    'trial_title': 'Ücretsiz Deneme',
    'trial_message': '24 saatlik ücretsiz deneme şu anda kullanılamıyor.',
    'ok': 'Tamam',
    'trial_once': 'Uygulamayı kullanmak için e-postanızı doğrulayın ve aboneliğinizi etkinleştirin',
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
    'activation_message': 'Aboneliğinizi tamamlamak için etkinleştirme kodunuzu girin.',
    'email_exists': 'Bu e-posta adresi zaten kayıtlı.',
    'bad_email': 'E-posta adresi geçersiz.',
    'weak_password': 'Şifre çok zayıf. En az 6 karakter kullanın.',
    'wrong_credentials': 'E-posta adresi veya şifre yanlış.',
    'too_many': 'Çok fazla deneme yapıldı. Daha sonra tekrar deneyin.',
    'network_error': 'İnternet bağlantısı kurulamadı. Bağlantınızı kontrol edip tekrar deneyin.',
    'operation_disabled': 'Firebase ayarlarında e-posta ile giriş etkin değil.',
    'unexpected_error': 'Beklenmeyen hata',
    'signup_note': 'E-posta adresinizle bir hesap oluşturun ve giriş yapmadan önce e-postanızı doğrulayın.',
    'login_note': 'Uygulamaya girmek için e-postanızı doğrulayın ve geçerli bir aboneliği etkinleştirin.',
    'forgot_password': 'Şifremi unuttum',
    'reset_sent': 'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.',
    'subscription_title': 'Aboneliğim',
    'subscription_required': 'Uygulamayı kullanmak için aktif abonelik gerekir.',
    'prices_title': 'Abonelik Fiyatları',
    'prices_loading': 'Fiyatlar yükleniyor...',
    'prices_unavailable': 'Fiyatlar şu anda alınamıyor. Lütfen yenileyin.',
    'price_not_set': 'Fiyat henüz belirlenmedi',
    'pricing_note': 'Fiyatlar bilgilendirme amaçlıdır. Aboneliği etkinleştirmek için yöneticiden alınan kod gerekir.',
    'plan_monthly': '1 ay',
    'plan_quarterly': '3 ay',
    'plan_semiannual': '6 ay',
    'plan_annual': '1 yıl',
    'plan_lifetime': 'Süresiz abonelik',
    'refresh_prices': 'Fiyatları yenile',
    'subscription_active': 'Abonelik aktif',
    'subscription_expired': 'Abonelik süresi doldu',
    'subscription_paused': 'Abonelik duraklatıldı',
    'subscription_missing': 'Bu hesap için henüz abonelik bulunmuyor.',
    'plan_name': 'Abonelik türü',
    'start_date': 'Başlangıç tarihi',
    'end_date': 'Bitiş tarihi',
    'lifetime': 'Süresiz',
    'activation_code': 'Etkinleştirme kodu',
    'activation_hint': 'Yöneticiden aldığınız kodu girin',
    'activate_now': 'Aboneliği etkinleştir',
    'refresh_subscription': 'Abonelik durumunu yenile',
    'continue_app': 'Uygulamaya devam et',
    'logout': 'Çıkış yap',
    'code_required': 'Lütfen etkinleştirme kodunu girin',
    'activation_success': 'Abonelik başarıyla etkinleştirildi.',
    'subscription_loaded': 'Abonelik bilgileri güncellendi.',
    'subscription_network_error': 'Abonelik hizmetine ulaşılamadı. Tekrar deneyin.',
    'subscription_paused_contact': 'Aboneliğiniz yönetici tarafından duraklatıldı. Lütfen yöneticiyle iletişime geçin.',
    'subscription_not_active': 'Uygulamaya girmek için geçerli bir abonelik gerekir.',
    'signed_out': 'Oturum kapatıldı.',
    'bank_transfer': 'Banka havalesi',
    'bank_transfer_desc': 'Bir ödeme talebi oluşturun, tutarı havale edin ve dekontu WhatsApp üzerinden gönderin.',
    'bank_details': 'Banka hesap bilgileri',
    'bank_name': 'Banka adı',
    'account_holder': 'Hesap sahibi',
    'iban': 'IBAN',
    'copy_iban': 'IBAN kopyala',
    'iban_copied': 'IBAN kopyalandı.',
    'choose_plan': 'Paket seçin',
    'your_whatsapp': 'WhatsApp numaranız',
    'your_whatsapp_hint': 'Örnek: 905XXXXXXXXX',
    'create_payment_request': 'Banka havalesi talebi oluştur',
    'payment_request_created': 'Ödeme talebi oluşturuldu. Tutarı havale edin ve dekontu WhatsApp ile gönderin.',
    'payment_request_existing': 'Bu paket için zaten açık bir ödeme talebiniz var.',
    'payment_request_id': 'Talep numarası',
    'amount_due': 'Ödenecek tutar',
    'open_whatsapp': 'Talep bilgilerini WhatsApp ile gönder',
    'attach_receipt_note': 'WhatsApp açıldığında havale dekontunun fotoğrafını manuel olarak ekleyip mesajı gönderin.',
    'bank_not_configured': 'Banka havalesi bilgileri henüz tamamlanmadı. Lütfen yöneticiyle iletişime geçin.',
    'payment_history': 'Önceki ödeme talepleri',
    'payment_pending': 'Havale incelemesi bekleniyor',
    'payment_approved': 'Ödeme onaylandı',
    'payment_rejected': 'Talep reddedildi',
    'payment_status': 'Talep durumu',
    'payment_created_at': 'Talep tarihi',
    'no_payment_requests': 'Henüz ödeme talebi yok.',
    'customer_whatsapp_required': 'Ülke koduyla birlikte WhatsApp numaranızı girin.',
    'whatsapp_launch_failed': 'WhatsApp açılamadı. Yönetici numarasını kopyalayıp WhatsApp üzerinden deneyin.',
    'payment_refresh': 'Talepleri yenile',
    'payment_instructions': 'Havale talimatları',
    'payment_note': 'Havale yapmadan dekont göndermeyin. Abonelik, yönetici paranın banka hesabına ulaştığını doğruladıktan sonra etkinleştirilir.',
    'open_payment_screen': 'Banka havalesi ile öde',
    'admin_whatsapp': 'Yönetici WhatsApp',
  },
};

String tr(BuildContext context, String key) {
  final language = Localizations.localeOf(context).languageCode;
  return translations[language]?[key] ?? translations['en']![key] ?? key;
}

// -----------------------------------------------------------------------------
// LANGUAGE SELECTOR
// -----------------------------------------------------------------------------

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

// -----------------------------------------------------------------------------
// APPLICATION
// -----------------------------------------------------------------------------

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

// -----------------------------------------------------------------------------
// WELCOME SCREEN
// -----------------------------------------------------------------------------

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void openPage(BuildContext context, String mode) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AccessPage(mode: mode)),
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
                  textAlign: TextAlign.center,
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

// -----------------------------------------------------------------------------
// ACCESS PAGE: SIGN UP, LOGIN, AND PASSWORD RESET
// -----------------------------------------------------------------------------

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
      await userRef.update({'language': language});
    }
  }

  Future<void> _openAfterLogin(User user) async {
    await _saveUserProfile(user);

    if (!mounted) return;

    if (widget.mode == 'activate') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SubscriptionScreen(user: user),
        ),
      );
      return;
    }

    try {
      final subscription = await ShamturApi.getSubscription(user);
      if (!mounted) return;

      if (isSubscriptionActive(subscription)) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => SubscriptionScreen(
              user: user,
              initialSubscription: subscription,
            ),
          ),
        );
      }
    } on ShamturApiException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
      // Keep the user signed in so that retrying does not require another login.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SubscriptionScreen(user: user)),
      );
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

        await credential.user?.reload();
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

        await user.getIdToken(true);
        await _openAfterLogin(user);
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

  Future<void> _sendPasswordReset() async {
    final email = _emailController.text.trim();
    if (email.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _showMessage(tr(context, 'enter_email'));
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _showMessage(tr(context, 'reset_sent'));
    } on FirebaseAuthException catch (error) {
      _showMessage(
        '${tr(context, 'unexpected_error')}: ${error.message ?? error.code}',
      );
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
                if (!isSignup)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: _isLoading ? null : _sendPasswordReset,
                      child: Text(tr(context, 'forgot_password')),
                    ),
                  ),
                const SizedBox(height: 18),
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

// -----------------------------------------------------------------------------
// SUBSCRIPTION SCREEN: CHECK STATUS, ACTIVATE, AND RENEW
// -----------------------------------------------------------------------------

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({
    super.key,
    required this.user,
    this.initialSubscription,
  });

  final User user;
  final Map<String, dynamic>? initialSubscription;

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final TextEditingController _codeController = TextEditingController();
  Map<String, dynamic>? _subscription;
  List<Map<String, dynamic>> _prices = [];
  bool _loadingStatus = false;
  bool _loadingPrices = false;
  bool _pricesFailed = false;
  bool _activating = false;

  @override
  void initState() {
    super.initState();
    _subscription = widget.initialSubscription;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshSubscription(showMessage: false);
      _refreshPrices();
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _message(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade800 : null,
      ),
    );
  }

  Future<void> _refreshSubscription({bool showMessage = true}) async {
    if (_loadingStatus) return;
    setState(() => _loadingStatus = true);
    try {
      final subscription = await ShamturApi.getSubscription(widget.user);
      if (!mounted) return;
      setState(() => _subscription = subscription);
      if (showMessage) _message(tr(context, 'subscription_loaded'));
    } on ShamturApiException catch (error) {
      if (mounted) _message(error.message, error: true);
    } finally {
      if (mounted) setState(() => _loadingStatus = false);
    }
  }

  Future<void> _refreshPrices() async {
    if (_loadingPrices) return;
    setState(() {
      _loadingPrices = true;
      _pricesFailed = false;
    });
    try {
      final prices = await ShamturApi.getPrices(widget.user);
      if (!mounted) return;
      setState(() {
        _prices = prices;
        _pricesFailed = false;
      });
    } on ShamturApiException {
      if (!mounted) return;
      setState(() => _pricesFailed = true);
    } finally {
      if (mounted) setState(() => _loadingPrices = false);
    }
  }

  String? _planTranslationKey(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    return switch (normalized) {
      'monthly' || 'شهر واحد' => 'plan_monthly',
      'quarterly' || '3 أشهر' || '3 اشهر' => 'plan_quarterly',
      'semiannual' || '6 أشهر' || '6 اشهر' => 'plan_semiannual',
      'annual' || 'سنة واحدة' => 'plan_annual',
      'lifetime' || 'اشتراك دائم' || 'دائم' || 'süresiz' || 'süresiz abonelik' => 'plan_lifetime',
      _ => null,
    };
  }

  String _planLabel(String? planKey, String? fallback) {
    final key = _planTranslationKey(planKey) ??
        _planTranslationKey(fallback);
    return key == null ? ((fallback?.trim().isNotEmpty ?? false) ? fallback! : '—') : tr(context, key);
  }

  // The Worker may store canonical plan names in Arabic. Always translate
  // known plan names using the currently selected app language.
  String _localizedSubscriptionPlanName() {
    final isLifetime = _subscription?['is_lifetime'] == true ||
        _subscription?['is_lifetime'] == 1 ||
        _subscription?['is_lifetime'] == '1';

    if (isLifetime) return tr(context, 'plan_lifetime');

    final rawName = (_subscription?['plan_name'] ?? '').toString().trim();
    final key = _planTranslationKey(rawName);

    if (key != null) return tr(context, key);
    return rawName.isEmpty ? '—' : rawName;
  }

  String _formatTryPrice(dynamic priceKurus) {
    final value = priceKurus is num
        ? priceKurus.toInt()
        : int.tryParse(priceKurus?.toString() ?? '') ?? 0;
    if (value <= 0) return tr(context, 'price_not_set');
    final lira = value / 100.0;
    final formatted = lira == lira.roundToDouble()
        ? lira.toStringAsFixed(0)
        : lira.toStringAsFixed(2);
    return '$formatted ₺';
  }

  Future<void> _activate() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      _message(tr(context, 'code_required'), error: true);
      return;
    }

    setState(() => _activating = true);
    try {
      final result = await ShamturApi.activateCode(widget.user, code);
      final rawSubscription = result['subscription'];
      if (rawSubscription is Map) {
        _subscription = Map<String, dynamic>.from(rawSubscription);
      } else {
        await _refreshSubscription(showMessage: false);
      }

      _codeController.clear();
      if (!mounted) return;

      if (isSubscriptionActive(_subscription)) {
        _message(tr(context, 'activation_success'));
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      } else {
        setState(() {});
        _message(
          tr(context, 'subscription_paused_contact'),
          error: true,
        );
      }
    } on ShamturApiException catch (error) {
      if (mounted) _message(error.message, error: true);
    } catch (error) {
      if (mounted) _message('$error', error: true);
    } finally {
      if (mounted) setState(() => _activating = false);
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  String _statusText() {
    if (_subscription == null) return tr(context, 'subscription_missing');
    switch (_subscription!['status']?.toString()) {
      case 'active':
        return tr(context, 'subscription_active');
      case 'paused':
        return tr(context, 'subscription_paused');
      case 'expired':
        return tr(context, 'subscription_expired');
      default:
        return tr(context, 'subscription_not_active');
    }
  }

  Color _statusColor() {
    if (isSubscriptionActive(_subscription)) return Colors.greenAccent;
    if (_subscription?['status']?.toString() == 'paused') {
      return Colors.orangeAccent;
    }
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final lifetime = _subscription?['is_lifetime'] == true ||
        _subscription?['is_lifetime'] == 1 ||
        _subscription?['is_lifetime'] == '1';

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'subscription_title')),
        actions: [
          IconButton(
            tooltip: tr(context, 'logout'),
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: panelColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: purpleColor.withOpacity(0.7)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.user.email ?? '',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(color: mutedColor, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        isSubscriptionActive(_subscription)
                            ? Icons.verified
                            : Icons.info_outline,
                        color: _statusColor(),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _statusText(),
                          style: TextStyle(
                            color: _statusColor(),
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      if (_loadingStatus)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _subscriptionInfoRow(
                    tr(context, 'plan_name'),
                    _localizedSubscriptionPlanName(),
                  ),
                  const Divider(color: Colors.white12, height: 22),
                  _subscriptionInfoRow(
                    tr(context, 'start_date'),
                    formatSubscriptionDate(_subscription?['starts_at']),
                  ),
                  const Divider(color: Colors.white12, height: 22),
                  _subscriptionInfoRow(
                    tr(context, 'end_date'),
                    lifetime
                        ? tr(context, 'lifetime')
                        : formatSubscriptionDate(_subscription?['expires_at']),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _loadingStatus ? null : _refreshSubscription,
                    icon: const Icon(Icons.refresh),
                    label: Text(tr(context, 'refresh_subscription')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(
              tr(context, 'subscription_required'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: mutedColor, height: 1.5),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: panelColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: purpleColor.withOpacity(0.6)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tr(context, 'prices_title'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        tooltip: tr(context, 'refresh_prices'),
                        onPressed: _loadingPrices ? null : _refreshPrices,
                        icon: const Icon(Icons.refresh, color: cyanColor),
                      ),
                    ],
                  ),
                  if (_loadingPrices && _prices.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (_pricesFailed && _prices.isEmpty)
                    Text(
                      tr(context, 'prices_unavailable'),
                      style: const TextStyle(color: Colors.orangeAccent),
                    )
                  else if (_prices.isEmpty)
                    Text(
                      tr(context, 'prices_unavailable'),
                      style: const TextStyle(color: mutedColor),
                    )
                  else
                    ..._prices.map((price) {
                      final planKey = price['plan_key']?.toString();
                      final planName = _planLabel(
                        planKey,
                        price['plan_name']?.toString(),
                      );
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            Expanded(child: Text(planName)),
                            const SizedBox(width: 12),
                            Text(
                              _formatTryPrice(price['price_kurus']),
                              style: const TextStyle(
                                color: cyanColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  const Divider(color: Colors.white12, height: 22),
                  Text(
                    tr(context, 'pricing_note'),
                    style: const TextStyle(
                      color: mutedColor,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BankTransferScreen(user: widget.user),
                    ),
                  );
                },
                icon: const Icon(Icons.account_balance),
                label: Text(tr(context, 'open_payment_screen')),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: panelColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cyanColor.withOpacity(0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tr(context, 'activation_code'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _codeController,
                    textDirection: TextDirection.ltr,
                    autocorrect: false,
                    enableSuggestions: false,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: tr(context, 'activation_hint'),
                      filled: true,
                      fillColor: bgColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: _activating ? null : _activate,
                      icon: _activating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.key),
                      label: Text(tr(context, 'activate_now')),
                    ),
                  ),
                ],
              ),
            ),
            if (_subscription?['status']?.toString() == 'paused') ...[
              const SizedBox(height: 14),
              _notice(tr(context, 'subscription_paused_contact')),
            ],
          ],
        ),
      ),
    );
  }

  Widget _subscriptionInfoRow(String label, String value) {
    return Row(
      children: [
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
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// BANK TRANSFER PAYMENT SCREEN
// -----------------------------------------------------------------------------

class BankTransferScreen extends StatefulWidget {
  const BankTransferScreen({super.key, required this.user});

  final User user;

  @override
  State<BankTransferScreen> createState() => _BankTransferScreenState();
}

class _BankTransferScreenState extends State<BankTransferScreen> {
  final TextEditingController _whatsappController = TextEditingController();
  Map<String, dynamic> _bank = {};
  List<Map<String, dynamic>> _prices = [];
  List<Map<String, dynamic>> _requests = [];
  Map<String, dynamic>? _createdRequest;
  String? _selectedPlan;
  bool _loading = true;
  bool _submitting = false;
  bool _refreshingRequests = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  @override
  void dispose() {
    _whatsappController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade800 : null,
      ),
    );
  }

  int _priceKurus(Map<String, dynamic> price) {
    final value = price['price_kurus'];
    return value is num ? value.toInt() : int.tryParse('$value') ?? 0;
  }

  String _formatPrice(dynamic raw) {
    final value = raw is num ? raw.toInt() : int.tryParse('$raw') ?? 0;
    if (value <= 0) return tr(context, 'price_not_set');
    final amount = value / 100.0;
    final formatted = amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    return '$formatted ₺';
  }

  String _planLabel(String? key, String? fallback) {
    final normalized = (key ?? fallback ?? '').trim().toLowerCase();
    switch (normalized) {
      case 'monthly':
      case 'شهر واحد':
        return tr(context, 'plan_monthly');
      case 'quarterly':
      case '3 أشهر':
      case '3 اشهر':
        return tr(context, 'plan_quarterly');
      case 'semiannual':
      case '6 أشهر':
      case '6 اشهر':
        return tr(context, 'plan_semiannual');
      case 'annual':
      case 'سنة واحدة':
        return tr(context, 'plan_annual');
      case 'lifetime':
      case 'اشتراك دائم':
      case 'دائم':
      case 'süresiz':
      case 'süresiz abonelik':
        return tr(context, 'plan_lifetime');
      default:
        return (fallback ?? key ?? '—').toString();
    }
  }

  Future<void> _loadPage() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final info = await ShamturApi.getPaymentInfo(widget.user);
      final rawBank = info['bank'];
      final rawPrices = info['prices'];
      if (rawBank is! Map || rawPrices is! List) {
        throw const ShamturApiException('بيانات التحويل أو الأسعار غير مكتملة.');
      }
      final prices = rawPrices
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
      final currentSelection = _selectedPlan;
      final available = prices.where((item) => _priceKurus(item) > 0).toList();
      setState(() {
        _bank = Map<String, dynamic>.from(rawBank);
        _prices = prices;
        if (currentSelection != null &&
            available.any((item) => item['plan_key']?.toString() == currentSelection)) {
          _selectedPlan = currentSelection;
        } else {
          _selectedPlan = available.isEmpty
              ? null
              : available.first['plan_key']?.toString();
        }
      });
      await _loadRequests(showErrors: false);
    } on ShamturApiException catch (error) {
      if (mounted) setState(() => _loadError = error.message);
    } catch (error) {
      if (mounted) setState(() => _loadError = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadRequests({bool showErrors = true}) async {
    if (_refreshingRequests) return;
    setState(() => _refreshingRequests = true);
    try {
      final requests = await ShamturApi.getMyPaymentRequests(widget.user);
      if (mounted) setState(() => _requests = requests);
    } on ShamturApiException catch (error) {
      if (showErrors) _showMessage(error.message, error: true);
    } finally {
      if (mounted) setState(() => _refreshingRequests = false);
    }
  }

  Future<void> _copyIban() async {
    final iban = (_bank['iban'] ?? '').toString();
    if (iban.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: iban));
    _showMessage(tr(context, 'iban_copied'));
  }

  Future<void> _createRequest() async {
    final plan = _selectedPlan;
    if (plan == null) {
      _showMessage(tr(context, 'price_not_set'), error: true);
      return;
    }
    final phone = _whatsappController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (phone.length < 8 || phone.length > 15) {
      _showMessage(tr(context, 'customer_whatsapp_required'), error: true);
      return;
    }

    setState(() => _submitting = true);
    try {
      final result = await ShamturApi.createPaymentRequest(
        user: widget.user,
        plan: plan,
        customerWhatsapp: phone,
      );
      if (!mounted) return;
      setState(() => _createdRequest = result);
      await _loadRequests(showErrors: false);
      _showMessage(result['already_pending'] == true
          ? tr(context, 'payment_request_existing')
          : tr(context, 'payment_request_created'));
    } on ShamturApiException catch (error) {
      if (mounted) _showMessage(error.message, error: true);
    } catch (error) {
      if (mounted) _showMessage(error.toString(), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _openWhatsApp() async {
    final request = _createdRequest;
    if (request == null) return;
    final adminNumber = (request['whatsapp_number'] ?? _bank['whatsapp_number'] ?? '')
        .toString()
        .replaceAll(RegExp(r'[^0-9]'), '');
    if (adminNumber.isEmpty) {
      _showMessage(tr(context, 'whatsapp_launch_failed'), error: true);
      return;
    }

    final requestId = (request['request_id'] ?? '').toString();
    final selected = _prices.where(
      (item) => item['plan_key']?.toString() == _selectedPlan,
    );
    final selectedPrice = selected.isEmpty ? request['amount_kurus'] : selected.first['price_kurus'];
    final planName = selected.isEmpty
        ? tr(context, 'subscription_title')
        : _planLabel(_selectedPlan, selected.first['plan_name']?.toString());
    final amount = _formatPrice(request['amount_kurus'] ?? selectedPrice);
    final message = [
      'SHAMTUR SCAN PROFESSIONAL',
      '${tr(context, 'payment_request_id')}: $requestId',
      '${tr(context, 'email')}: ${widget.user.email ?? ''}',
      '${tr(context, 'choose_plan')}: $planName',
      '${tr(context, 'amount_due')}: $amount',
      '${tr(context, 'your_whatsapp')}: ${_whatsappController.text.trim()}',
      tr(context, 'attach_receipt_note'),
    ].join('\n');

    final uri = Uri.https('wa.me', '/$adminNumber', {'text': message});
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        _showMessage(tr(context, 'whatsapp_launch_failed'), error: true);
      }
    } catch (_) {
      if (mounted) _showMessage(tr(context, 'whatsapp_launch_failed'), error: true);
    }
  }

  String _requestStatus(String? status) {
    switch (status) {
      case 'pending_review':
        return tr(context, 'payment_pending');
      case 'approved':
        return tr(context, 'payment_approved');
      case 'rejected':
        return tr(context, 'payment_rejected');
      default:
        return status ?? '—';
    }
  }

  Color _requestStatusColor(String? status) {
    switch (status) {
      case 'approved':
        return Colors.greenAccent;
      case 'rejected':
        return Colors.redAccent;
      default:
        return Colors.orangeAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final availablePrices = _prices.where((item) => _priceKurus(item) > 0).toList();
    final selectedPrice = availablePrices.where(
      (item) => item['plan_key']?.toString() == _selectedPlan,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'bank_transfer')),
        actions: [
          IconButton(
            tooltip: tr(context, 'payment_refresh'),
            onPressed: _loading ? null : _loadPage,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_loadError!, textAlign: TextAlign.center),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: _loadPage,
                            icon: const Icon(Icons.refresh),
                            label: Text(tr(context, 'payment_refresh')),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      Text(
                        tr(context, 'bank_transfer_desc'),
                        style: const TextStyle(color: mutedColor, height: 1.5),
                      ),
                      const SizedBox(height: 18),
                      if (_bank['bank_name'] == null ||
                          (_bank['bank_name'] ?? '').toString().isEmpty ||
                          (_bank['account_holder'] ?? '').toString().isEmpty ||
                          (_bank['iban'] ?? '').toString().isEmpty) ...[
                        _notice(tr(context, 'bank_not_configured')),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.all(17),
                          decoration: BoxDecoration(
                            color: panelColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: cyanColor.withOpacity(0.45)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionHeader(Icons.account_balance, tr(context, 'bank_details')),
                              const SizedBox(height: 16),
                              _detailRow(tr(context, 'bank_name'), (_bank['bank_name'] ?? '').toString()),
                              const Divider(color: Colors.white12, height: 22),
                              _detailRow(tr(context, 'account_holder'), (_bank['account_holder'] ?? '').toString()),
                              const Divider(color: Colors.white12, height: 22),
                              Text(tr(context, 'iban'), style: const TextStyle(color: mutedColor, fontSize: 12)),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  Expanded(
                                    child: SelectableText(
                                      (_bank['iban'] ?? '').toString(),
                                      textDirection: TextDirection.ltr,
                                      style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: tr(context, 'copy_iban'),
                                    onPressed: _copyIban,
                                    icon: const Icon(Icons.copy, color: cyanColor),
                                  ),
                                ],
                              ),
                              if ((_bank['transfer_instructions'] ?? '').toString().trim().isNotEmpty) ...[
                                const Divider(color: Colors.white12, height: 22),
                                Text(tr(context, 'payment_instructions'), style: const TextStyle(color: mutedColor, fontSize: 12)),
                                const SizedBox(height: 6),
                                Text((_bank['transfer_instructions'] ?? '').toString()),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(17),
                          decoration: BoxDecoration(
                            color: panelColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: purpleColor.withOpacity(0.65)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(tr(context, 'choose_plan'), style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 10),
                              if (availablePrices.isEmpty)
                                Text(tr(context, 'prices_unavailable'), style: const TextStyle(color: Colors.orangeAccent))
                              else
                                DropdownButtonFormField<String>(
                                  value: _selectedPlan,
                                  isExpanded: true,
                                  dropdownColor: panelColor,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: bgColor,
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  items: availablePrices.map((price) {
                                    final key = price['plan_key']?.toString();
                                    return DropdownMenuItem<String>(
                                      value: key,
                                      child: Text(
                                        '${_planLabel(key, price['plan_name']?.toString())} — ${_formatPrice(price['price_kurus'])}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedPlan = value;
                                      _createdRequest = null;
                                    });
                                  },
                                ),
                              if (selectedPrice.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text(
                                  '${tr(context, 'amount_due')}: ${_formatPrice(selectedPrice.first['price_kurus'])}',
                                  style: const TextStyle(color: cyanColor, fontSize: 18, fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                              const SizedBox(height: 16),
                              Text(tr(context, 'your_whatsapp'), style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _whatsappController,
                                keyboardType: TextInputType.phone,
                                textDirection: TextDirection.ltr,
                                decoration: InputDecoration(
                                  hintText: tr(context, 'your_whatsapp_hint'),
                                  prefixIcon: const Icon(Icons.phone_android),
                                  filled: true,
                                  fillColor: bgColor,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 50,
                                child: FilledButton.icon(
                                  onPressed: _submitting || availablePrices.isEmpty ? null : _createRequest,
                                  icon: _submitting
                                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                      : const Icon(Icons.request_quote),
                                  label: Text(tr(context, 'create_payment_request')),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(tr(context, 'payment_note'), style: const TextStyle(color: mutedColor, fontSize: 11, height: 1.5)),
                            ],
                          ),
                        ),
                        if (_createdRequest != null) ...[
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(17),
                            decoration: BoxDecoration(
                              color: panelColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.greenAccent.withOpacity(0.5)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(tr(context, 'payment_request_created'), style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 10),
                                _detailRow(tr(context, 'payment_request_id'), (_createdRequest!['request_id'] ?? '').toString()),
                                const SizedBox(height: 8),
                                _detailRow(tr(context, 'amount_due'), _formatPrice(_createdRequest!['amount_kurus'])),
                                const SizedBox(height: 14),
                                FilledButton.icon(
                                  onPressed: _openWhatsApp,
                                  icon: const Icon(Icons.chat),
                                  label: Text(tr(context, 'open_whatsapp')),
                                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF168C54)),
                                ),
                                const SizedBox(height: 10),
                                Text(tr(context, 'attach_receipt_note'), style: const TextStyle(color: mutedColor, fontSize: 11, height: 1.5)),
                              ],
                            ),
                          ),
                        ],
                      ],
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(child: Text(tr(context, 'payment_history'), style: const TextStyle(fontWeight: FontWeight.bold))),
                          IconButton(
                            tooltip: tr(context, 'payment_refresh'),
                            onPressed: _refreshingRequests ? null : _loadRequests,
                            icon: const Icon(Icons.refresh, color: cyanColor),
                          ),
                        ],
                      ),
                      if (_requests.isEmpty)
                        Text(tr(context, 'no_payment_requests'), style: const TextStyle(color: mutedColor))
                      else
                        ..._requests.map((item) {
                          final status = item['status']?.toString();
                          return Container(
                            margin: const EdgeInsets.only(top: 9),
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: panelColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: Text(_planLabel(null, item['plan_name']?.toString()), style: const TextStyle(fontWeight: FontWeight.bold))),
                                    Text(_formatPrice(item['amount_kurus']), style: const TextStyle(color: cyanColor, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 7),
                                Text(_requestStatus(status), style: TextStyle(color: _requestStatusColor(status), fontSize: 12)),
                                Text('${tr(context, 'payment_created_at')}: ${formatSubscriptionDate(item['created_at'])}', style: const TextStyle(color: mutedColor, fontSize: 11)),
                                if (status == 'rejected' && (item['rejection_note'] ?? '').toString().isNotEmpty)
                                  Text(item['rejection_note'].toString(), style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: const TextStyle(color: mutedColor, fontSize: 12))),
        const SizedBox(width: 12),
        Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600))),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// HOME SCREEN
// -----------------------------------------------------------------------------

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
            tooltip: tr(context, 'subscription_title'),
            onPressed: () {
              final user = FirebaseAuth.instance.currentUser;
              if (user == null) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SubscriptionScreen(user: user),
                ),
              );
            },
            icon: const Icon(Icons.card_membership_outlined),
          ),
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
                            color: connected ? Colors.greenAccent : Colors.orange,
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

// -----------------------------------------------------------------------------
// SETTINGS SCREEN
// -----------------------------------------------------------------------------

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
                const Divider(color: Colors.white12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.card_membership, color: cyanColor),
                  title: Text(tr(context, 'subscription_title')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SubscriptionScreen(user: user),
                      ),
                    );
                  },
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.logout, color: Colors.orangeAccent),
                  title: Text(tr(context, 'logout')),
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// DTC DIAGNOSTICS SCREEN
// -----------------------------------------------------------------------------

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

// -----------------------------------------------------------------------------
// REUSABLE UI
// -----------------------------------------------------------------------------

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

// -----------------------------------------------------------------------------
// OTHER MODULES
// -----------------------------------------------------------------------------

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
