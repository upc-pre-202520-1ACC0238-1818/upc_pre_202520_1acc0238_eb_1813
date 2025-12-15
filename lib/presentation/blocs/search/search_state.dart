import 'package:upc_pre_202520_1acc0238_eb_1813/domain/model/player.dart';

abstract class SearchState {}
class SearchInitial extends SearchState {}
class SearchLoading extends SearchState {}
class SearchLoaded extends SearchState {
  final List<Player> players;
  SearchLoaded(this.players);
}
class SearchError extends SearchState {
  final String message;
  SearchError(this.message);
}