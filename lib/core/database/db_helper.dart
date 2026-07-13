import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._init();
  static Database? _database;
  DbHelper._init();

  Future<Database> get database async => _database ??= await _initDB('tahu_gak_pro.db');

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    return await openDatabase(join(dbPath, filePath), version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. Profil Pengguna & Koin
    await db.execute('CREATE TABLE user_profile (id INTEGER PRIMARY KEY, coins INTEGER)');
    await db.insert('user_profile', {'id': 1, 'coins': 500});

    // 2. Inventory Power-Ups
    await db.execute('CREATE TABLE inventory (item_id TEXT PRIMARY KEY, quantity INTEGER)');
    await db.insert('inventory', {'item_id': '5050', 'quantity': 2});
    await db.insert('inventory', {'item_id': 'freeze', 'quantity': 1});

    // 3. Tabel Kuis
    await db.execute('CREATE TABLE quizzes (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, category TEXT, high_score INTEGER DEFAULT 0)');

    // 4. Tabel Pertanyaan
    await db.execute('CREATE TABLE questions (id INTEGER PRIMARY KEY AUTOINCREMENT, quiz_id INTEGER, question_text TEXT, time_limit INTEGER, FOREIGN KEY (quiz_id) REFERENCES quizzes (id) ON DELETE CASCADE)');

    // 5. Tabel Pilihan Jawaban
    await db.execute('CREATE TABLE options (id INTEGER PRIMARY KEY AUTOINCREMENT, question_id INTEGER, option_text TEXT, is_correct INTEGER, FOREIGN KEY (question_id) REFERENCES questions (id) ON DELETE CASCADE)');

    // SEED DATA TRIVIA AWAL
    int qzId = await db.insert('quizzes', {'title': 'Fakta Unik Dunia', 'category': 'Sains & Alam'});
    
    int q1 = await db.insert('questions', {'quiz_id': qzId, 'question_text': 'Tahu gak? Hewan apa yang tidak bisa melompat?', 'time_limit': 15});
    await db.insert('options', {'question_id': q1, 'option_text': 'Gajah', 'is_correct': 1});
    await db.insert('options', {'question_id': q1, 'option_text': 'Kangguru', 'is_correct': 0});
    await db.insert('options', {'question_id': q1, 'option_text': 'Katak', 'is_correct': 0});
    await db.insert('options', {'question_id': q1, 'option_text': 'Kambing', 'is_correct': 0});
  }

  // ---- AMBIL DATA UNTUK UI HOME & GAMEPLAY (YANG MEMPERBAIKI ERROR MERAH) ----
  
  // Fungsi untuk mengambil semua daftar kuis di halaman utama
  Future<List<Map<String, dynamic>>> fetchQuizzes() async {
    final db = await database;
    return await db.query('quizzes');
  }

  // Fungsi untuk mengambil detail soal & opsi berdasarkan ID Kuis (Lengkap dengan Parameter)
  Future<List<Map<String, dynamic>>> fetchQuizData(int quizId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT q.id as q_id, q.question_text, q.time_limit, 
             o.id as o_id, o.option_text, o.is_correct
      FROM questions q
      JOIN options o ON q.id = o.question_id
      WHERE q.quiz_id = ?
    ''', [quizId]);
  }

  // ---- CRUD FITUR CREATOR STUDIO ----
  Future<int> createCustomQuiz(String title, String category) async {
    final db = await database;
    return await db.insert('quizzes', {'title': title, 'category': category});
  }

  Future<void> addQuestion(int quizId, String text, List<Map<String, dynamic>> options) async {
    final db = await database;
    int qId = await db.insert('questions', {'quiz_id': quizId, 'question_text': text, 'time_limit': 15});
    for (var opt in options) {
      await db.insert('options', {'question_id': qId, 'option_text': opt['text'], 'is_correct': opt['is_correct']});
    }
  }

  Future<void> deleteQuiz(int id) async {
    final db = await database;
    await db.delete('quizzes', where: 'id = ?', whereArgs: [id]);
  }

  // ---- FITUR EKONOMI & POWER-UPS ----
  Future<int> getCoins() async {
    final db = await database;
    var res = await db.query('user_profile', where: 'id = 1');
    return res.first['coins'] as int;
  }

  Future<void> updateCoins(int amount) async {
    final db = await database;
    await db.rawUpdate('UPDATE user_profile SET coins = coins + ? WHERE id = 1', [amount]);
  }

  Future<Map<String, int>> getInventory() async {
    final db = await database;
    var res = await db.query('inventory');
    return {for (var item in res) item['item_id'] as String: item['quantity'] as int};
  }

  Future<void> useItem(String itemId) async {
    final db = await database;
    await db.rawUpdate('UPDATE inventory SET quantity = quantity - 1 WHERE item_id = ? AND quantity > 0', [itemId]);
  }
}