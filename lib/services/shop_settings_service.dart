import 'package:shared_preferences/shared_preferences.dart';

class ShopSettingsService {
  static const _kShopName = 'shop_name';
  static const _kAddress = 'shop_address';
  static const _kPhone = 'shop_phone';
  static const _kPrinterMac = 'printer_mac';

  Future<void> saveSettings({
    required String shopName,
    required String address,
    required String phone,
    required String printerMac,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kShopName, shopName.trim());
    await prefs.setString(_kAddress, address.trim());
    await prefs.setString(_kPhone, phone.trim());
    await prefs.setString(_kPrinterMac, printerMac.trim());
  }

  Future> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'shopName': prefs.getString(_kShopName) ?? 'මගේ කඩේ',
      'address': prefs.getString(_kAddress) ?? 'සීදුව, ශ්‍රී ලංකාව',
      'phone': prefs.getString(_kPhone) ?? '077-0000000',
      'printerMac': prefs.getString(_kPrinterMac) ?? '',
    };
  }
}
