// import 'package:sqflite/sqflite.dart';
// import 'package:path/path.dart';
// import 'package:flutter/material.dart';

// class Booking {
//   final int? id;
//   final String departure;
//   final String destination;
//   final String date;
//   final String time;
//   final String busName;
//   final String busType;
//   final String passenger;

//   Booking({
//     this.id,
//     required this.departure,
//     required this.destination,
//     required this.date,
//     required this.time,
//     required this.busName,
//     required this.busType,
//     required this.passenger,
//   });

//   // Convert a Booking into a Map object
//   Map<String, dynamic> toMap() {
//     return {
//       'id': id,
//       'departure': departure,
//       'destination': destination,
//       'date': date,
//       'time': time,
//       'busName': busName,
//       'busType': busType,
//       'passenger': passenger,
//     };
//   }

//   // Extract a Booking object from a Map object
//   factory Booking.fromMap(Map<String, dynamic> map) {
//     return Booking(
//       id: map['id'],
//       departure: map['departure'],
//       destination: map['destination'],
//       date: map['date'],
//       time: map['time'],
//       busName: map['busName'],
//       busType: map['busType'],
//       passenger: map['passenger'],
//     );
//   }
// }

// class DatabaseHelper {
//   static const _databaseName = 'booking_database.db';
//   static const _databaseVersion = 1;

//   static const table = 'bookings';
//   static const columnId = 'id';
//   static const columnDeparture = 'departure';
//   static const columnDestination = 'destination';
//   static const columnDate = 'date';
//   static const columnTime = 'time';
//   static const columnBusName = 'busName';
//   static const columnBusType = 'busType';
//   static const columnPassenger = 'passenger';

//   // Singleton instance of DatabaseHelper
//   static final DatabaseHelper instance = DatabaseHelper._init();

//   // Database helper instance
//   static Database? _database;

//   DatabaseHelper._init();

//   // Get the database instance
//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDB();
//     return _database!;
//   }

//   // Initialize the database
//   Future<Database> _initDB() async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, _databaseName);

//     return openDatabase(path, version: _databaseVersion, onCreate: _onCreate);
//   }

//   // Create the table
//   Future _onCreate(Database db, int version) async {
//     await db.execute('''
//       CREATE TABLE $table (
//         $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
//         $columnDeparture TEXT NOT NULL,
//         $columnDestination TEXT NOT NULL,
//         $columnDate TEXT NOT NULL,
//         $columnTime TEXT NOT NULL,
//         $columnBusName TEXT NOT NULL,
//         $columnBusType TEXT NOT NULL,
//         $columnPassenger TEXT NOT NULL
//       )
//     ''');
//   }

//   // Insert a new booking into the database
//   Future<int> insertBooking(Booking booking) async {
//     final db = await instance.database;
//     return await db.insert(table, booking.toMap());
//   }

//   // Fetch all bookings from the database
//   Future<List<Booking>> getBookings() async {
//     final db = await instance.database;
//     final result = await db.query(table);
//     return result.map((map) => Booking.fromMap(map)).toList();
//   }
// }
