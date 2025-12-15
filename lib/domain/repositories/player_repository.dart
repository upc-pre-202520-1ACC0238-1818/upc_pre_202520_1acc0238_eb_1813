import 'package:upc_pre_202520_1acc0238_eb_1813/domain/model/player.dart';

abstract class PlayerRepository {
  Future<List<Player>> getPlayersByPosition(String position);
  Future<void> toggleFavorite(Player player);
  Future<List<Player>> getFavorites();
  Future<void> updatePlayer(Player player);
  Future<int> getSelectedCount();
}