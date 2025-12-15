import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/domain/repositories/player_repository.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_event.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final PlayerRepository repository;
  FavoritesBloc(this.repository) : super(FavoritesInitial()) {
    on<LoadFavorites>((event, emit) async {
      emit(FavoritesLoading());
      try {
        final favs = await repository.getFavorites();
        final count = await repository.getSelectedCount();
        emit(FavoritesLoaded(favs, count));
      } catch (e) {
        emit(FavoritesError(e.toString()));
      }
    });

    on<RemoveFavorite>((event, emit) async {
      try {
        await repository.toggleFavorite(event.player);
        add(LoadFavorites());
      } catch (e) {
        emit(FavoritesError(e.toString()));
      }
    });

    on<EditFavorite>((event, emit) async {
      try {
        await repository.updatePlayer(event.player);
        add(LoadFavorites());
      } catch (e) {
        emit(FavoritesError(e.toString()));
      }
    });
  }
}