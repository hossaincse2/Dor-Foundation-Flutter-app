// ========================================
// FILE: lib/services/database_helper.dart - ULTIMATE FIX
// ========================================
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('blood_donation.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);

      print('📁 Database path: $path');

      return await openDatabase(
        path,
        version: 1,
        onCreate: _createDB,
        onOpen: (db) {
          print('✅ Database opened successfully');
        },
      );
    } catch (e) {
      print('❌ Error initializing database: $e');
      rethrow;
    }
  }

  Future<void> _createDB(Database db, int version) async {
    try {
      print('🔨 Creating database tables...');

      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';
      const intType = 'INTEGER NOT NULL';
      const realType = 'REAL NOT NULL';

      // Create users table
      await db.execute('''
        CREATE TABLE users (
          id $idType,
          name $textType,
          email $textType UNIQUE,
          password $textType,
          phone $textType,
          bloodType $textType,
          location $textType,
          latitude $realType,
          longitude $realType,
          dateOfBirth $textType,
          isActive $intType,
          createdAt $textType
        )
      ''');
      print('✅ Users table created');

      // Create blood_donations table
      await db.execute('''
        CREATE TABLE blood_donations (
          id $idType,
          userId $intType,
          donationDate $textType,
          location $textType,
          hospitalName $textType,
          FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');
      print('✅ Blood donations table created');

      // Create money_donations table
      await db.execute('''
        CREATE TABLE money_donations (
          id $idType,
          userId $intType,
          amount $realType,
          donationDate $textType,
          purpose $textType,
          recipientName $textType,
          FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');
      print('✅ Money donations table created');
      print('✅ All database tables created successfully!');
    } catch (e) {
      print('❌ Error creating tables: $e');
      rethrow;
    }
  }

  // User Operations
  Future<int> createUser(Map<String, dynamic> user) async {
    try {
      final db = await database;
      final id = await db.insert(
        'users',
        user,
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      print('✅ User created with ID: $id');
      return id;
    } catch (e) {
      print('❌ Error creating user: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    try {
      final db = await database;
      final results = await db.query(
        'users',
        where: 'LOWER(email) = ? AND password = ?',
        whereArgs: [email.toLowerCase(), password],
      );

      if (results.isNotEmpty) {
        print('✅ User logged in: ${results.first['email']}');
        return results.first;
      }

      print('❌ Invalid credentials');
      return null;
    } catch (e) {
      print('❌ Error during login: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getActiveDonors() async {
    try {
      final db = await database;
      final results = await db.query(
        'users',
        where: 'isActive = ?',
        whereArgs: [1],
      );
      print('✅ Found ${results.length} active donors');
      return results;
    } catch (e) {
      print('❌ Error getting active donors: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> searchDonorsByBloodType(String bloodType) async {
    try {
      final db = await database;
      final results = await db.query(
        'users',
        where: 'bloodType = ? AND isActive = ?',
        whereArgs: [bloodType, 1],
      );
      return results;
    } catch (e) {
      print('❌ Error searching donors: $e');
      return [];
    }
  }

  // Blood Donation Operations
  Future<int> addBloodDonation(Map<String, dynamic> donation) async {
    try {
      final db = await database;
      final id = await db.insert('blood_donations', donation);
      print('✅ Blood donation recorded with ID: $id');
      return id;
    } catch (e) {
      print('❌ Error adding blood donation: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getUserBloodDonations(int userId) async {
    try {
      final db = await database;
      final results = await db.query(
        'blood_donations',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'donationDate DESC',
      );
      return results;
    } catch (e) {
      print('❌ Error getting user blood donations: $e');
      return [];
    }
  }

  Future<int> getBloodDonationCount(int userId) async {
    try {
      final db = await database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM blood_donations WHERE userId = ?',
        [userId],
      );
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      print('❌ Error getting donation count: $e');
      return 0;
    }
  }

  Future<String?> getLastDonationDate(int userId) async {
    try {
      final db = await database;
      final result = await db.query(
        'blood_donations',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'donationDate DESC',
        limit: 1,
      );
      return result.isNotEmpty ? result.first['donationDate'] as String : null;
    } catch (e) {
      print('❌ Error getting last donation date: $e');
      return null;
    }
  }

  // Money Donation Operations
  Future<int> addMoneyDonation(Map<String, dynamic> donation) async {
    try {
      final db = await database;
      final id = await db.insert('money_donations', donation);
      print('✅ Money donation recorded with ID: $id');
      return id;
    } catch (e) {
      print('❌ Error adding money donation: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getMoneyDonations() async {
    try {
      final db = await database;
      final results = await db.rawQuery('''
        SELECT m.*, u.name as donorName 
        FROM money_donations m
        INNER JOIN users u ON m.userId = u.id
        ORDER BY m.donationDate DESC
      ''');
      return results;
    } catch (e) {
      print('❌ Error getting money donations: $e');
      return [];
    }
  }

  // Close database
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      print('✅ Database closed');
    }
  }
}