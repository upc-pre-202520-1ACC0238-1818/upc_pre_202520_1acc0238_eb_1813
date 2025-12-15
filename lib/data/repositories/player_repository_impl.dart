import 'package:upc_pre_202520_1acc0238_eb_1813/core/preferences/app_preferences.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/local/player_dao.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/local/player_entity.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/remote/player_dto.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/remote/player_service.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/domain/model/player.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/domain/repositories/player_repository.dart';

class PlayerRepositoryImpl implements PlayerRepository {
  final PlayerDao dao;
  final PlayerService service;
  final AppPreferences prefs;

  PlayerRepositoryImpl(this.dao, this.service, [AppPreferences? preferences])
      : prefs = preferences ?? AppPreferences();
  @override
  Future<List<Player>> getFavorites() async {
    try {
      final entities = await dao.fetchAll();
      return entities.map((e) => e.toDomain(isFavourite: true)).toList();
    } catch (e) {
      throw Future.error('Exception: $e');
    }
  }

  @override
  Future<List<Player>> getPlayersByPosition(String position) async {
    try {
      final List<PlayerDto> dtos = await service.getPlayersByPosition(position);
      final Set<String> favouritesIds =await dao.fetchAllPlayersIds();

      return dtos.map((e) => e.toDomain().copyWith(isFavourite: favouritesIds.contains(e.id))).toList();
    } catch (e) {
      return Future.error('Exception: $e');
    }
  }

  @override
  Future<void> toggleFavorite(Player player) async {
    if (player.isFavourite) {
      await dao.delete(player.id);
      await prefs.decrementSelectedCount();
    } else {
      final entity = PlayerEntity.fromDomain(player);
      await dao.insert(entity);
      await prefs.incrementSelectedCount();
    }
  }

  @override
  Future<int> getSelectedCount() async {
    return prefs.getSelectedCount();
  }

  @override
  Future<void> updatePlayer(Player player) {
    final entity = PlayerEntity.fromDomain(player);
    return dao.update(entity);
  }
  
}