import 'package:upc_pre_202520_1acc0238_eb_1813/domain/model/player.dart';

abstract class FavoritesState {}
class FavoritesInitial extends FavoritesState {}
class FavoritesLoading extends FavoritesState {}
class FavoritesLoaded extends FavoritesState {
  final List<Player> favorites;
  final int selectedCount;
  FavoritesLoaded(this.favorites, this.selectedCount);
}
class FavoritesError extends FavoritesState {
  final String message;
  FavoritesError(this.message);
}