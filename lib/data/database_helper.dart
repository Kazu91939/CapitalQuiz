import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/capital.dart';
import '../models/judge.dart';
import '../models/quiz_data.dart';

class DatabaseHelper {
  static const String _dbName = "capitals.sqlite";
  static const int _version = 1;
  static const String tableName = "Capitals";

  // シングルトンの設定
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), _dbName);
    return await openDatabase(
      path,
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // テーブル作成と初期データ投入
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,  -- idを主キーに追加
        question TEXT,                         -- PRIMARY KEYを削除
        answer TEXT,
        detail TEXT,
        area TEXT,
        judge INTEGER
      )
    ''');

    // QuizDataから初期データを投入 (JavaのTransaction + SQLiteStatementに相当)
    await db.transaction((txn) async {
      final List<Capital> initialData = QuizData.quizDataList;
      for (var capital in initialData) {
        await txn.insert(
          tableName,
          capital.toMap(), // 先ほどCapitalクラスに追加したtoMap()を利用
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      await db.execute("DROP TABLE IF EXISTS $tableName");
      await _onCreate(db, newVersion);
    }
  }

  // --- 以降、データ操作用メソッド (DAO的な役割) ---

  /// 全データ取得
  Future<List<Capital>> getAllCapitals() async {
    final db = await instance.database;
    final result = await db.query(tableName);
    return result.map((json) => Capital.fromMap(json)).toList();
  }

  /// 特定の条件（苦手、未学習など）で取得
  Future<List<Capital>> getCapitalsByJudge(Judge judge) async {
    final db = await instance.database;
    final result = await db.query(
      tableName,
      where: 'judge = ?',
      whereArgs: [judge.id],
    );
    return result.map((json) => Capital.fromMap(json)).toList();
  }

  /// 正誤判定の更新
  Future<int> updateJudge(int id, Judge judge) async {
    final db = await instance.database;
    return await db.update(
      tableName,
      {'judge': judge.id},
      where: 'id = ?', // idで更新
      whereArgs: [id],
    );
  }
}