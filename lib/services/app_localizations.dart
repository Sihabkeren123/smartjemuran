// lib/services/app_localizations.dart
import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  // 🆕 DELEGATE
  static const LocalizationsDelegate<AppLocalizations> delegate = AppLocalizationsDelegate();

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'settings': 'Settings',
      'userProfile': 'Smart Clothesline User',
      'premium': 'Premium',
      'deviceStatus': 'Device Status',
      'esp32SmartClothesline': 'ESP32 Smart Clothesline',
      'connected': 'Connected',
      'disconnected': 'Disconnected',
      'lastUpdate': 'Last update',
      'testConnection': 'Test Connection',
      'notifications': 'Notifications',
      'pushNotifications': 'Push Notifications',
      'pushNotificationsDesc': 'Receive notifications for status changes',
      'rainNotifications': 'Rain Notifications',
      'rainNotificationsDesc': 'Alerts when rain is detected',
      'systemNotifications': 'System Notifications',
      'systemNotificationsDesc': 'Connection and system status updates',
      'system': 'System',
      'darkMode': 'Dark Mode',
      'darkModeDesc': 'Use dark theme for the app',
      'language': 'Language',
      'deviceSettings': 'Device Settings',
      'testConnectionDesc': 'Test connection to ESP32 device',
      'resetSystem': 'Reset System',
      'resetSystemDesc': 'Reset all settings to default',
      'about': 'About',
      'appVersion': 'App Version',
      'buildNumber': 'Build Number',
      'lastUpdateDate': 'Last Update',
      'privacyPolicy': 'Privacy Policy',
      'termsOfService': 'Terms of Service',
      'cancel': 'Cancel',
      'reset': 'Reset',
      'close': 'Close',
      'selectLanguage': 'Select Language',
      'testing': 'Testing...',
    },
    'id': {
      'settings': 'Pengaturan',
      'userProfile': 'Pengguna Smart Jemuran',
      'premium': 'Premium',
      'deviceStatus': 'Status Perangkat',
      'esp32SmartClothesline': 'ESP32 Smart Jemuran',
      'connected': 'Terhubung',
      'disconnected': 'Terputus',
      'lastUpdate': 'Terakhir update',
      'testConnection': 'Test Koneksi',
      'notifications': 'Notifikasi',
      'pushNotifications': 'Push Notifications',
      'pushNotificationsDesc': 'Terima notifikasi saat ada perubahan status',
      'rainNotifications': 'Notifikasi Hujan',
      'rainNotificationsDesc': 'Peringatan saat sensor mendeteksi hujan',
      'systemNotifications': 'Notifikasi Sistem',
      'systemNotificationsDesc': 'Update status koneksi dan sistem',
      'system': 'Sistem',
      'darkMode': 'Mode Gelap',
      'darkModeDesc': 'Gunakan tema gelap untuk aplikasi',
      'language': 'Bahasa',
      'deviceSettings': 'Pengaturan Perangkat',
      'testConnectionDesc': 'Uji koneksi ke perangkat ESP32',
      'resetSystem': 'Reset Sistem',
      'resetSystemDesc': 'Reset semua pengaturan ke default',
      'about': 'Tentang',
      'appVersion': 'Versi Aplikasi',
      'buildNumber': 'Nomor Build',
      'lastUpdateDate': 'Update Terakhir',
      'privacyPolicy': 'Kebijakan Privasi',
      'termsOfService': 'Syarat & Ketentuan',
      'cancel': 'Batal',
      'reset': 'Reset',
      'close': 'Tutup',
      'selectLanguage': 'Pilih Bahasa',
      'testing': 'Testing...',
    },
  };

  String get settings => _localizedValues[locale.languageCode]!['settings']!;
  String get userProfile => _localizedValues[locale.languageCode]!['userProfile']!;
  String get premium => _localizedValues[locale.languageCode]!['premium']!;
  String get deviceStatus => _localizedValues[locale.languageCode]!['deviceStatus']!;
  String get esp32SmartClothesline => _localizedValues[locale.languageCode]!['esp32SmartClothesline']!;
  String get connected => _localizedValues[locale.languageCode]!['connected']!;
  String get disconnected => _localizedValues[locale.languageCode]!['disconnected']!;
  String get lastUpdate => _localizedValues[locale.languageCode]!['lastUpdate']!;
  String get testConnection => _localizedValues[locale.languageCode]!['testConnection']!;
  String get notifications => _localizedValues[locale.languageCode]!['notifications']!;
  String get pushNotifications => _localizedValues[locale.languageCode]!['pushNotifications']!;
  String get pushNotificationsDesc => _localizedValues[locale.languageCode]!['pushNotificationsDesc']!;
  String get rainNotifications => _localizedValues[locale.languageCode]!['rainNotifications']!;
  String get rainNotificationsDesc => _localizedValues[locale.languageCode]!['rainNotificationsDesc']!;
  String get systemNotifications => _localizedValues[locale.languageCode]!['systemNotifications']!;
  String get systemNotificationsDesc => _localizedValues[locale.languageCode]!['systemNotificationsDesc']!;
  String get system => _localizedValues[locale.languageCode]!['system']!;
  String get darkMode => _localizedValues[locale.languageCode]!['darkMode']!;
  String get darkModeDesc => _localizedValues[locale.languageCode]!['darkModeDesc']!;
  String get language => _localizedValues[locale.languageCode]!['language']!;
  String get deviceSettings => _localizedValues[locale.languageCode]!['deviceSettings']!;
  String get testConnectionDesc => _localizedValues[locale.languageCode]!['testConnectionDesc']!;
  String get resetSystem => _localizedValues[locale.languageCode]!['resetSystem']!;
  String get resetSystemDesc => _localizedValues[locale.languageCode]!['resetSystemDesc']!;
  String get about => _localizedValues[locale.languageCode]!['about']!;
  String get appVersion => _localizedValues[locale.languageCode]!['appVersion']!;
  String get buildNumber => _localizedValues[locale.languageCode]!['buildNumber']!;
  String get lastUpdateDate => _localizedValues[locale.languageCode]!['lastUpdateDate']!;
  String get privacyPolicy => _localizedValues[locale.languageCode]!['privacyPolicy']!;
  String get termsOfService => _localizedValues[locale.languageCode]!['termsOfService']!;
  String get cancel => _localizedValues[locale.languageCode]!['cancel']!;
  String get reset => _localizedValues[locale.languageCode]!['reset']!;
  String get close => _localizedValues[locale.languageCode]!['close']!;
  String get selectLanguage => _localizedValues[locale.languageCode]!['selectLanguage']!;
  String get testing => _localizedValues[locale.languageCode]!['testing']!;
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'id'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    // ✅ FIX: Ganti SynchronousFuture dengan Future.value
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}