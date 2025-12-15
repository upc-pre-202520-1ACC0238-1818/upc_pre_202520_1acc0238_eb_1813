import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/domain/repositories/player_repository.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/search/search_event.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/search/search_state.dart';
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final PlayerRepository repository;
  SearchBloc(this.repository) : super(SearchInitial()) {
    on<SearchPlayers>((e, emit) async {
      emit(SearchLoading());
      try {
        final list = await repository.getPlayersByPosition(e.position);
        emit(SearchLoaded(list));
      } catch (ex) {
        emit(SearchError(ex.toString()));
      }
    });

    on<ToggleFavFromSearch>((e, emit) async {
      try {
        await repository.toggleFavorite(e.player);
        if (state is SearchLoaded) {
          final current = (state as SearchLoaded).players;
          final updated = current.map((p) => p.id == e.player.id ? p.copyWith(isFavourite: !p.isFavourite) : p).toList();
          emit(SearchLoaded(updated));
        }
      } catch (ex) {
        emit(SearchError(ex.toString()));
      }
    });
  }
}