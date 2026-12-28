import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminAuth {
  static const _hashKey = 'admin_pin_hash';
  static const _saltKey = 'admin_pin_salt';
  static const _attemptsKey = 'admin_attempts';
  static const _lockUntilKey = 'admin_lock_until';
  static const maxAttempts = 5;
  static const lockMinutes = 15;

  static String _hash(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }
  static String _newSalt() {
    final r = Random.secure();
    return List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  }
  static Future<bool> isSetup() async {
    final p = await SharedPreferences.getInstance();
    return p.containsKey(_hashKey);
  }
  static Future<bool> isLocked() async {
    final p = await SharedPreferences.getInstance();
    final until = p.getInt(_lockUntilKey) ?? 0;
    return DateTime.now().millisecondsSinceEpoch < until;
  }
  static Future<bool> verify(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    if (await isLocked()) return false;
    final salt = prefs.getString(_saltKey) ?? '';
    final stored = prefs.getString(_hashKey) ?? '';
    if (_hash(pin, salt) == stored) {
      await prefs.setInt(_attemptsKey, 0);
      return true;
    }
    final attempts = (prefs.getInt(_attemptsKey) ?? 0) + 1;
    await prefs.setInt(_attemptsKey, attempts);
    if (attempts >= maxAttempts) {
      await prefs.setInt(_lockUntilKey, DateTime.now().add(const Duration(minutes: lockMinutes)).millisecondsSinceEpoch);
    }
    return false;
  }
  static Future<void> setPin(String newPin) async {
    final prefs = await SharedPreferences.getInstance();
    final salt = _newSalt();
    await prefs.setString(_saltKey, salt);
    await prefs.setString(_hashKey, _hash(newPin, salt));
    await prefs.setInt(_attemptsKey, 0);
    await prefs.remove(_lockUntilKey);
  }
  // First-time setup only. After setup, change via Change PIN screen.
  static Future<void> setupIfNeeded(String pin) async {
    if (!await isSetup()) await setPin(pin);
  }
}
