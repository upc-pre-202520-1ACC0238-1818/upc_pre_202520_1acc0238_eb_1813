import 'package:flutter/material.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/domain/model/player.dart';

class PlayerListTile extends StatelessWidget {
  final Player player;
  final VoidCallback? onToggleFavorite; // aún se usa en algunos contextos
  final VoidCallback? onSelect; // nuevo: para registrar en SQLite (Search)
  final VoidCallback? onInfo;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showId;
  final bool showPhoto;
  final bool showHeight;
  final bool showFavorite; // si false, no mostrar icono favorito

  const PlayerListTile({
    super.key,
    required this.player,
    this.onToggleFavorite,
    this.onSelect,
    this.onInfo,
    this.onEdit,
    this.onDelete,
    this.showId = false,
    this.showPhoto = false,
    this.showHeight = false,
    this.showFavorite = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: ListTile(
        leading: showPhoto && player.foto.isNotEmpty
            ? Image.network(
                player.foto,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
              )
            : CircleAvatar(child: Text(player.nombre.isNotEmpty ? player.nombre[0] : '?')),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showId) Text('Id: ${player.id}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(player.nombre),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pais: ${player.pais}'),
            Text('Edad: ${player.edad} • Posición: ${player.posicion}'),
            Text('Peso: ${player.peso}'),
            if (showHeight) Text('Altura: ${player.altura?.toString() ?? '-'}'),
            Text('Partidos selección: ${player.partidosSeleccion}'),
            Text('Nº camiseta: ${player.numeroCamiseta}'),
            if (player.golesSeleccion >= 0) Text('Goles selección: ${player.golesSeleccion}'),
            if (player.mundialesJugados >= 0) Text('Mundiales jugados: ${player.mundialesJugados}'),
          ],
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onInfo != null) IconButton(onPressed: onInfo, icon: const Icon(Icons.info_outline)),
            if (onEdit != null) IconButton(onPressed: onEdit, icon: const Icon(Icons.edit)),
            if (onDelete != null) IconButton(onPressed: onDelete, icon: const Icon(Icons.delete)),
            // Si onSelect está definido, mostramos un icono de "seleccionar"
            if (onSelect != null)
              IconButton(
                onPressed: onSelect,
                icon: Icon(
                  player.isFavourite ? Icons.check_box : Icons.person_add,
                  color: player.isFavourite ? Colors.green : null,
                ),
              )
            else if (showFavorite && onToggleFavorite != null)
              IconButton(
                onPressed: onToggleFavorite,
                icon: Icon(player.isFavourite ? Icons.favorite : Icons.favorite_border,
                    color: player.isFavourite ? Colors.red : null),
              ),
          ],
        ),
      ),
    );
  }
}