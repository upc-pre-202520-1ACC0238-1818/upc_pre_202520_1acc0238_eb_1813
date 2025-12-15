import 'package:upc_pre_202520_1acc0238_eb_1813/domain/model/player.dart';

class PlayerEntity {
  final String id;
  final String nombre;
  final String pais;
  final int edad;
  final String posicion;
  final int peso;
  final int golesSeleccion;
  final int partidosSeleccion;
  final int mundialesJugados;
  final int numeroCamiseta;

  const PlayerEntity({
    required this.id,
    required this.nombre,
    required this.pais,
    required this.edad,
    required this.posicion,
    required this.peso,
    required this.golesSeleccion,
    required this.partidosSeleccion,
    required this.mundialesJugados,
    required this.numeroCamiseta,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'pais': pais,
      'edad': edad,
      'posicion': posicion,
      'peso': peso,
      'goles_seleccion': golesSeleccion,
      'partidos_seleccion': partidosSeleccion,
      'mundiales_jugados': mundialesJugados,
      'numero_camiseta': numeroCamiseta,
    };
  }

  factory PlayerEntity.fromMap(Map<String, dynamic> map) {
    return PlayerEntity(
      id: map['id'] as String? ?? '',
      nombre: map['nombre'] as String? ?? '',
      pais: map['pais'] as String? ?? '',
      edad: map['edad'] as int? ?? 0,
      posicion: map['posicion'] as String? ?? '',
      peso: map['peso'] as int? ?? 0,
      golesSeleccion: map['goles_seleccion'] as int? ?? 0,
      partidosSeleccion: map['partidos_seleccion'] as int? ?? 0,
      mundialesJugados: map['mundiales_jugados'] as int? ?? 0,
      numeroCamiseta: map['numero_camiseta'] as int? ?? 0,
    );
  }

  factory PlayerEntity.fromDomain(Player player) {
    return PlayerEntity(
      id: player.id,
      nombre: player.nombre,
      pais: player.pais,
      edad: player.edad,
      posicion: player.posicion,
      peso: player.peso,
      golesSeleccion: player.golesSeleccion,
      partidosSeleccion: player.partidosSeleccion,
      mundialesJugados: player.mundialesJugados,
      numeroCamiseta: player.numeroCamiseta,
    );
  }

  Player toDomain({bool isFavourite = false}) {
    return Player(
      id: id,
      nombre: nombre,
      pais: pais,
      edad: edad,
      posicion: posicion,
      peso: peso,
      golesSeleccion: golesSeleccion,
      partidosSeleccion: partidosSeleccion,
      mundialesJugados: mundialesJugados,
      numeroCamiseta: numeroCamiseta,
      foto: '',
      altura: null,
      isFavourite: isFavourite,
    );
  }
}
