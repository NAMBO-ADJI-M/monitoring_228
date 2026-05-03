import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/media_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'monitoring_228.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medias(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        type TEXT,
        logo TEXT,
        isSelected INTEGER
      )
    ''');
    
    // Insertion des données initiales
    List<MediaModel> initialMedias = [
      MediaModel(name: 'Radio Lomé', type: 'Radio FM', logo: 'RL'),
      MediaModel(name: 'Victoire FM', type: 'Radio FM', logo: 'VF'),
      MediaModel(name: 'TVT', type: 'Télévision', logo: 'TV'),
      MediaModel(name: 'Kara FM', type: 'Radio FM', logo: 'KF'),
      MediaModel(name: 'Zephyr FM', type: 'Radio FM', logo: 'ZF'),
      MediaModel(name: 'New World TV', type: 'Télévision', logo: 'NW'),
      MediaModel(name: 'Sport FM', type: 'Radio FM', logo: 'SF'),
      MediaModel(name: 'Canal FM', type: 'Radio FM', logo: 'CF'),
      MediaModel(name: 'Nana FM', type: 'Radio FM', logo: 'NF'),
    ];

    for (var media in initialMedias) {
      await db.insert('medias', media.toMap());
    }
  }

  Future<List<MediaModel>> getMedias() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('medias');
    return List.generate(maps.length, (i) {
      return MediaModel.fromMap(maps[i]);
    });
  }

  Future<void> updateMedia(MediaModel media) async {
    final db = await database;
    await db.update(
      'medias',
      media.toMap(),
      where: 'id = ?',
      whereArgs: [media.id],
    );
  }
}
