import 'package:upc_pre_202520_1acc0238_eb_1813/core/constants/database_constants.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/core/database/app_database.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/local/player_entity.dart';

class PlayerDao {
  Future<void> insert(PlayerEntity entity) async {
    final db = await AppDatabase().database;
    await db.insert(DatabaseConstants.playersTableName, entity.toMap());
  }

  Future<void> update(PlayerEntity entity) async {
    final db = await AppDatabase().database;
    await db.update(
      DatabaseConstants.playersTableName,
      entity.toMap(),
      where: 'id = ?',
      whereArgs: [entity.id],
    );
  }
  
  Future<void> delete(String id) async {
    final db = await AppDatabase().database;
    await db.delete(
        DatabaseConstants.playersTableName,
        where: 'id = ?',
        whereArgs: [id]
    );
  }

  Future<Set<String>> fetchAllPlayersIds() async {
    final db = await AppDatabase().database;
    final maps = await db.query(
        DatabaseConstants.playersTableName
    );

    return maps.map((map) => map['id'] as String).toSet();
  }

  Future<List<PlayerEntity>> fetchAll() async {
    final db = await AppDatabase().database;
    final maps = await db.query(DatabaseConstants.playersTableName);
    return maps.map((map) => PlayerEntity.fromMap(map)).toList();
  }
}