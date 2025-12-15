import 'package:upc_pre_202520_1acc0238_eb_1813/domain/model/player.dart';

class PlayerDto {
  final String id;
  final String nombre;
  final String pais;
  final int edad;
  final String posicion;
  final String clubActual;
  final String fechaNacimiento;
  final String lugarNacimiento;
  final double altura;
  final int peso;
  final int golesSeleccion;
  final int partidosSeleccion;
  final int mundialesJugados;
  final int numeroCamiseta;
  final String foto;

  const PlayerDto({
    required this.id,
    required this.nombre,
    required this.pais,
    required this.edad,
    required this.posicion,
    required this.clubActual,
    required this.fechaNacimiento,
    required this.lugarNacimiento,
    required this.altura,
    required this.peso,
    required this.golesSeleccion,
    required this.partidosSeleccion,
    required this.mundialesJugados,
    required this.numeroCamiseta,
    required this.foto,
  });

factory PlayerDto.fromJson(Map<String, dynamic> json) {
    final id = json["id"]?.toString() ?? '';
    final nombre = json["nombre"];
    final pais = json["pais"];
    final edad = json["edad"];
    final posicion = json["posicion"];
    final clubActual = json["club_actual"];
    final fechaNacimiento = json["fecha_nacimiento"];
    final lugarNacimiento = json["lugar_nacimiento"];
    final altura = json["altura"];
    final peso = json["peso"];
    final golesSeleccion = json["goles_seleccion"];
    final partidosSeleccion = json["partidos_seleccion"];
    final mundialesJugados = json["mundiales_jugados"];
    final numeroCamiseta = json["numero_camiseta"];
    final foto = json["foto"];


    return PlayerDto(
      id: id,
      nombre: nombre,
      pais: pais,
      edad: edad,
      posicion: posicion,
      clubActual: clubActual,
      fechaNacimiento: fechaNacimiento,
      lugarNacimiento: lugarNacimiento,
      altura: altura,
      peso: peso,
      golesSeleccion: golesSeleccion,
      partidosSeleccion: partidosSeleccion,
      mundialesJugados: mundialesJugados,
      numeroCamiseta: numeroCamiseta,
      foto: foto,
    );
  }

  Player toDomain() {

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
      foto: foto,
      altura: altura,
      isFavourite: false,
    );

  }

}