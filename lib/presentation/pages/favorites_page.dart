import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/local/player_dao.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/remote/player_service.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/repositories/player_repository_impl.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/domain/model/player.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_bloc.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_event.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_state.dart';
import '../widgets/player_list_tile.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late final FavoritesBloc _bloc;

  @override
  void initState() {
    super.initState();
    final repo = PlayerRepositoryImpl(PlayerDao(), PlayerService());
    _bloc = FavoritesBloc(repo)..add(LoadFavorites());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  Future<void> _edit(Player p) async {
    final nombreCtrl = TextEditingController(text: p.nombre);
    final posicionCtrl = TextEditingController(text: p.posicion);

    final result = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Editar jugador'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
            TextField(controller: posicionCtrl, decoration: const InputDecoration(labelText: 'Posición')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (posicionCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('La posición no puede estar vacía')));
                return;
              }
              Navigator.pop(c, true);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (result == true) {
      final updated = Player(
        id: p.id,
        nombre: nombreCtrl.text,
        pais: p.pais,
        edad: p.edad,
        posicion: posicionCtrl.text.trim(),
        peso: p.peso,
        golesSeleccion: p.golesSeleccion,
        partidosSeleccion: p.partidosSeleccion,
        mundialesJugados: p.mundialesJugados,
        numeroCamiseta: p.numeroCamiseta,
        foto: p.foto,
        altura: p.altura,
        isFavourite: p.isFavourite,
      );
      _bloc.add(EditFavorite(updated));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<FavoritesBloc, FavoritesState>(
            builder: (context, state) {
              final count = (state is FavoritesLoaded) ? state.selectedCount : 0;
              return Text('Seleccionados (${count})');
            },
          ),
        ),
        body: BlocBuilder<FavoritesBloc, FavoritesState>(
          builder: (context, state) {
            if (state is FavoritesLoading) return const Center(child: CircularProgressIndicator());
            if (state is FavoritesError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
            if (state is FavoritesLoaded) {
              final favs = state.favorites;
              // Mostrar lista + footer con la preferencia (selectedCount)
              if (favs.isEmpty) {
                return const Center(child: Text('No hay jugadores seleccionados'));
              }

              final footerText = 'Cantidad en preferencia: ${state.selectedCount}';

              return ListView.builder(
                itemCount: favs.length + 1, // +1 para el footer
                itemBuilder: (context, i) {
                  if (i < favs.length) {
                    final p = favs[i];
                    return PlayerListTile(
                      player: p,
                      showFavorite: false,
                      onEdit: () => _edit(p),
                      onDelete: () => _bloc.add(RemoveFavorite(p)),
                    );
                  } else {
                    // Footer al final de la lista
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: Center(
                        child: Text(
                          footerText,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}