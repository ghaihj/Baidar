// import 'package:sqflite/sqflite.dart';
// import 'package:path/path.dart';

// class DatabaseHelper {
//   DatabaseHelper._();
//   static final DatabaseHelper instance = DatabaseHelper._();

//   static Database? _db;

//   Future<Database> get db async {
//     _db ??= await _initDb();
//     return _db!;
//   }

//   Future<Database> _initDb() async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, 'baidar.db');

//     return openDatabase(
//       path,
//       version: 1,
//       onConfigure: (db) async {
//         await db.execute('PRAGMA foreign_keys = ON');
//       },
//       onCreate: (db, version) async {
//         // كتالوج النباتات (يجي من pull)
//         await db.execute('''
//           CREATE TABLE plants (
//             id INTEGER PRIMARY KEY,          -- نفس id تبع الباك
//             name_ar TEXT,
//             name_en TEXT,
//             updated_at TEXT,
//             data TEXT NOT NULL               -- الـ JSON الكامل للنبتة
//           )
//         ''');

//         // نباتات المستخدم (تنشاء offline + push)
//         await db.execute('''
//           CREATE TABLE user_plants (
//             uuid TEXT PRIMARY KEY,           -- يتولد بالجهاز
//             user_plant_id INTEGER,           -- id الباك (بعد أول sync)
//             plant_id INTEGER NOT NULL,
//             planted_at TEXT,
//             notes TEXT,
//             sync_status TEXT NOT NULL DEFAULT 'pending',  -- pending / synced / deleted
//             updated_at TEXT NOT NULL
//           )
//         ''');

//         // التذكيرات
//         await db.execute('''
//           CREATE TABLE reminders (
//             local_id INTEGER PRIMARY KEY AUTOINCREMENT,   -- Notification ID
//             uuid TEXT UNIQUE NOT NULL,
//             reminder_id INTEGER,          -- id الباك (بعد أول sync)
//             user_plant_uuid TEXT NOT NULL,
//             type TEXT NOT NULL,           -- watering / fertilizing / pruning / harvesting
//             next_due_at TEXT NOT NULL,     -- ISO UTC
//             frequency_days INTEGER,
//             is_active INTEGER NOT NULL DEFAULT 1,
//             sync_status TEXT NOT NULL DEFAULT 'pending',
//             updated_at TEXT NOT NULL,
//             FOREIGN KEY (user_plant_uuid) REFERENCES user_plants (uuid)
//           )
//         ''');

//         // حالة المزامنة (آخر server_time من pull)
//         await db.execute('''
//           CREATE TABLE sync_state (
//             key TEXT PRIMARY KEY,
//             value TEXT
//           )
//         ''');
//       },
//     );
//   }
// }