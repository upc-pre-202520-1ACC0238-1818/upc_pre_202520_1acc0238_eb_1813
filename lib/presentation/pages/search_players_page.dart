import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/local/player_dao.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/remote/player_service.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/repositories/player_repository_impl.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/domain/model/player.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_bloc.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_event.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/search/search_bloc.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/search/search_event.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/search/search_state.dart';
import '../widgets/player_list_tile.dart';

class SearchPlayersPage extends StatefulWidget {
  const SearchPlayersPage({super.key});
  @override
  State<SearchPlayersPage> createState() => _SearchPlayersPageState();
}

class _SearchPlayersPageState extends State<SearchPlayersPage> {
  final TextEditingController _controller = TextEditingController();

  late final SearchBloc _bloc;

  @override
  void initState() {
    super.initState();
    final repo = PlayerRepositoryImpl(PlayerDao(), PlayerService());
    _bloc = SearchBloc(repo);
  }

  @override
  void dispose() {
    _bloc.close();
    _controller.dispose();
    super.dispose();
  }

  void _onSearch() {
    final pos = _controller.text.trim();
    if (pos.isEmpty) return;
    _bloc.add(SearchPlayers(pos));
  }

  void _toggle(Player p) {
    _bloc.add(ToggleFavFromSearch(p));
    // Ensure favorites are refreshed globally
    context.read<FavoritesBloc>().add(LoadFavorites());
  }

  void _showDetails(BuildContext context, Player p) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(p.nombre),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (p.foto.isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  height: 160,
                  child: Image.network(
                    p.foto,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 80),
                  ),
                ),
              const SizedBox(height: 8),
              Text('Id: ${p.id}'),
              Text('País: ${p.pais}'),
              Text('Edad: ${p.edad}'),
              Text('Posición: ${p.posicion}'),
              Text('Peso: ${p.peso}'),
              Text('Altura: ${p.altura?.toString() ?? '-'}'),
              Text('Partidos selección: ${p.partidosSeleccion}'),
              Text('Nº camiseta: ${p.numeroCamiseta}'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cerrar')),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        appBar: AppBar(title: const Text('Buscar jugadores')),
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                onSubmitted: (_) => _onSearch(),
                decoration: InputDecoration(
                  labelText: 'Ingresar posición',
                  suffixIcon: IconButton(onPressed: _onSearch, icon: const Icon(Icons.search)),
                ),
              ),
              const SizedBox(height: 12),
              BlocBuilder<SearchBloc, SearchState>(
                builder: (context, state) {
                  if (state is SearchLoading) return const Center(child: CircularProgressIndicator());
                  if (state is SearchError) return Text(state.message, style: const TextStyle(color: Colors.red));
                  if (state is SearchLoaded) {
                    final players = state.players;
                    if (players.isEmpty) return const Center(child: Text('No se encontraron jugadores'));
                    return Expanded(
                      child: ListView.builder(
                        itemCount: players.length,
                        itemBuilder: (context, i) {
                          final p = players[i];
                          return PlayerListTile(
                            player: p,
                            showId: true,
                            showPhoto: true,
                            showHeight: true,
                            onSelect: () => _toggle(p), // accion de selección -> registra en SQLite
                            onInfo: () => _showDetails(context, p), // opcional: abrir modal con ficha
                          );
                        },
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}