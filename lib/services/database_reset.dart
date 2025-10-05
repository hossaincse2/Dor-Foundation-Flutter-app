// ========================================
// FILE: lib/services/database_reset.dart
// DEVELOPMENT ONLY - Remove in production
// ========================================
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'database_helper.dart';

class DatabaseReset {
  // Reset entire database (Development only)
  static Future<void> resetDatabase() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'blood_donation.db');

      // Close existing connection
      final db = await DatabaseHelper.instance.database;
      await db.close();

      // Delete database file
      await deleteDatabase(path);

      print('✅ Database reset successfully!');
    } catch (e) {
      print('❌ Error resetting database: $e');
    }
  }

  // Clear all users only
  static Future<void> clearAllUsers() async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete('users');
      await db.delete('blood_donations');
      await db.delete('money_donations');
      print('✅ All users cleared!');
    } catch (e) {
      print('❌ Error clearing users: $e');
    }
  }

  // Check if email exists
  static Future<bool> emailExists(String email) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email.toLowerCase()],
      );
      return result.isNotEmpty;
    } catch (e) {
      print('❌ Error checking email: $e');
      return false;
    }
  }
}