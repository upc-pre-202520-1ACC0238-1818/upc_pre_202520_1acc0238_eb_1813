import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_bloc.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_event.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_state.dart';
import 'search_players_page.dart';
import 'favorites_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UPC Players'), centerTitle: true),
      body: Column(
        children: [
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                Image.asset(
                  'assets/app_game_logo.webp',
                  width: 160,
                  height: 160,
                  fit: BoxFit.contain,
                  semanticLabel: 'UPC Players logo',
                ),
                const SizedBox(height: 16),
                const Text('UPC Players', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          BlocBuilder<FavoritesBloc, FavoritesState>(
            builder: (context, state) {
              final count = state is FavoritesLoaded ? state.selectedCount : 0;
              return Text('Jugadores seleccionados: $count', style: const TextStyle(fontSize: 16));
            },
          ),
          const Spacer(),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 24.0),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchPlayersPage()))
                      .then((_) => context.read<FavoritesBloc>().add(LoadFavorites())),
                  icon: const Icon(Icons.search),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Buscar jugadores'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesPage()))
                      .then((_) => context.read<FavoritesBloc>().add(LoadFavorites())),
                  icon: const Icon(Icons.favorite),
                  label: const Text('Seleccionados'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}