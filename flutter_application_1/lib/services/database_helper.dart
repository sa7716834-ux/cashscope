import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cashscope.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textUniqueType = 'TEXT NOT NULL UNIQUE';

    await db.execute('''
CREATE TABLE users (
  id $idType,
  username $textUniqueType,
  email $textUniqueType,
  password_hash $textType,
  role $textType
)
''');
  }

  Future<User?> createUser(User user) async {
    final db = await instance.database;
    
    // Check if user or email already exists to prevent duplicate insertion error
    final List<Map<String, dynamic>> existingUser = await db.query(
      'users',
      where: 'username = ? OR email = ?',
      whereArgs: [user.username, user.email],
    );

    if (existingUser.isNotEmpty) {
      return null; // Username or email already exists
    }

    final id = await db.insert('users', user.toMap());
    return User(
      id: id,
      username: user.username,
      email: user.email,
      passwordHash: user.passwordHash,
      role: user.role,
    );
  }

  Future<User?> getUser(String username) async {
    final db = await instance.database;

    final maps = await db.query(
      'users',
      columns: ['id', 'username', 'email', 'password_hash', 'role'],
      where: 'username = ?',
      whereArgs: [username],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    } else {
      return null;
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
