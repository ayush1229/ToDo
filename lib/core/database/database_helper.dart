import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_service.dart';
import 'package:sqflite/sqflite.dart';

/// Provider for the database instance
final databaseProvider = FutureProvider<Database>((ref) async {
  final dbService = DatabaseService();
  return await dbService.database;
});
