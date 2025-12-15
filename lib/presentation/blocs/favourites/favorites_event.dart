import 'package:upc_pre_202520_1acc0238_eb_1813/domain/model/player.dart';

abstract class FavoritesEvent {}
class LoadFavorites extends FavoritesEvent {}
class RemoveFavorite extends FavoritesEvent {
  final Player player;
  RemoveFavorite(this.player);
}
class EditFavorite extends FavoritesEvent {
  final Player player;
  EditFavorite(this.player);
}