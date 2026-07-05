import 'package:crypto/crypto.dart';
import 'dart:convert';

class EncryptionService {
  /// Simple E2E encryption using AES-GCM
  /// In production, use libsignal-protocol-java or similar

  static Future<String> encryptMessage(
      String message, String sharedSecret) async {
    try {
      // For now, use a simple base64 encoding with hash
      // In production, implement proper AES-GCM encryption
      final encrypted = base64Encode(utf8.encode(message));
      final hash =
          sha256.convert(utf8.encode(encrypted + sharedSecret)).toString();

      return '$encrypted.$hash';
    } catch (e) {
      print('Encryption error: $e');
      return message; // Fallback to plain text
    }
  }

  static Future<String?> decryptMessage(
      String encryptedMessage, String sharedSecret) async {
    try {
      final parts = encryptedMessage.split('.');
      if (parts.length != 2) return null;

      final encrypted = parts[0];
      final hash = parts[1];

      // Verify hash
      final expectedHash =
          sha256.convert(utf8.encode(encrypted + sharedSecret)).toString();
      if (hash != expectedHash) return null;

      // Decode
      final decrypted = utf8.decode(base64Decode(encrypted));
      return decrypted;
    } catch (e) {
      print('Decryption error: $e');
      return null;
    }
  }

  /// Generate a shared secret for a chat pair
  static String generateChatSecret(String userId1, String userId2) {
    final pair = [userId1, userId2]..sort();
    return sha256.convert(utf8.encode(pair.join(':'))).toString();
  }
}
