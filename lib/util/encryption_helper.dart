import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';
import 'dart:convert';

class EncryptionHelper {
  // Kunci enkripsi - dalam aplikasi nyata, simpan ini dengan aman
  static final _key = Key.fromUtf8(
    'my32CharacterSecretKey123456789!',
  ); // 32 karakter
  static final _iv = IV.fromUtf8('my16CharacterIV!'); // 16 karakter
  static final _encrypter = Encrypter(AES(_key));

  /// Hash password menggunakan SHA-256
  static String hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Enkripsi data sensitif
  static String encryptData(String data) {
    if (data.isEmpty) return '';
    try {
      final encrypted = _encrypter.encrypt(data, iv: _iv);
      return encrypted.base64;
    } catch (e) {
      print('Error encrypting data: $e');
      return data; // fallback
    }
  }

  /// Dekripsi data sensitif
  static String decryptData(String encryptedData) {
    if (encryptedData.isEmpty) return '';
    try {
      final encrypted = Encrypted.fromBase64(encryptedData);
      return _encrypter.decrypt(encrypted, iv: _iv);
    } catch (e) {
      print('Error decrypting data: $e');
      return encryptedData; // fallback
    }
  }

  /// Verifikasi password dengan hash yang tersimpan
  static bool verifyPassword(String inputPassword, String storedHash) {
    String inputHash = hashPassword(inputPassword);
    return inputHash == storedHash;
  }
}
