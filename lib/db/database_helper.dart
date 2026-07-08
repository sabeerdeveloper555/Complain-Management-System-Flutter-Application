import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/announcement.dart';
import '../models/citizen.dart';
import '../models/complaint.dart';
import '../models/feedback_item.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'complaint_management.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE citizens (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        contact TEXT NOT NULL,
        address TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        passwordHash TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE complaints (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        citizenId INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        location TEXT NOT NULL,
        imagePath TEXT,
        status TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (citizenId) REFERENCES citizens (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE announcements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE feedback (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        citizenId INTEGER NOT NULL,
        message TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (citizenId) REFERENCES citizens (id) ON DELETE CASCADE
      )
    ''');
  }

  // ---------------- Citizens ----------------

  Future<int> insertCitizen(Citizen citizen) async {
    final db = await database;
    return db.insert('citizens', citizen.toMap()..remove('id'));
  }

  Future<Citizen?> getCitizenByUsername(String username) async {
    final db = await database;
    final rows = await db.query(
      'citizens',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Citizen.fromMap(rows.first);
  }

  Future<Citizen?> getCitizenById(int id) async {
    final db = await database;
    final rows = await db.query('citizens', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Citizen.fromMap(rows.first);
  }

  Future<List<Citizen>> getAllCitizens() async {
    final db = await database;
    final rows = await db.query('citizens', orderBy: 'createdAt DESC');
    return rows.map((e) => Citizen.fromMap(e)).toList();
  }

  // ---------------- Complaints ----------------

  Future<int> insertComplaint(Complaint complaint) async {
    final db = await database;
    return db.insert('complaints', complaint.toMap()..remove('id'));
  }

  Future<List<Complaint>> getComplaintsByCitizen(int citizenId) async {
    final db = await database;
    final rows = await db.query(
      'complaints',
      where: 'citizenId = ?',
      whereArgs: [citizenId],
      orderBy: 'createdAt DESC',
    );
    return rows.map((e) => Complaint.fromMap(e)).toList();
  }

  Future<List<Complaint>> getAllComplaints() async {
    final db = await database;
    final rows = await db.query('complaints', orderBy: 'createdAt DESC');
    return rows.map((e) => Complaint.fromMap(e)).toList();
  }

  Future<int> updateComplaintStatus(int id, String status) async {
    final db = await database;
    return db.update(
      'complaints',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteComplaint(int id) async {
    final db = await database;
    return db.delete('complaints', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Announcements ----------------

  Future<int> insertAnnouncement(Announcement announcement) async {
    final db = await database;
    return db.insert('announcements', announcement.toMap()..remove('id'));
  }

  Future<List<Announcement>> getAllAnnouncements() async {
    final db = await database;
    final rows = await db.query('announcements', orderBy: 'createdAt DESC');
    return rows.map((e) => Announcement.fromMap(e)).toList();
  }

  Future<int> deleteAnnouncement(int id) async {
    final db = await database;
    return db.delete('announcements', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Feedback ----------------

  Future<int> insertFeedback(FeedbackItem feedback) async {
    final db = await database;
    return db.insert('feedback', feedback.toMap()..remove('id'));
  }

  Future<List<FeedbackItem>> getAllFeedback() async {
    final db = await database;
    final rows = await db.query('feedback', orderBy: 'createdAt DESC');
    return rows.map((e) => FeedbackItem.fromMap(e)).toList();
  }

  Future<List<FeedbackItem>> getFeedbackByCitizen(int citizenId) async {
    final db = await database;
    final rows = await db.query(
      'feedback',
      where: 'citizenId = ?',
      whereArgs: [citizenId],
      orderBy: 'createdAt DESC',
    );
    return rows.map((e) => FeedbackItem.fromMap(e)).toList();
  }
}
