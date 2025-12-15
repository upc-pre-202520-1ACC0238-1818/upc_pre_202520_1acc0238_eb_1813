import 'package:upc_pre_202520_1acc0238_eb_1813/domain/model/player.dart';

abstract class SearchEvent {}
class SearchPlayers extends SearchEvent {
  final String position;
  SearchPlayers(this.position);
}
class ToggleFavFromSearch extends SearchEvent {
  final Player player;
  ToggleFavFromSearch(this.player);
}