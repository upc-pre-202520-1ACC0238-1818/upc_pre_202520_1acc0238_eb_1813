class Player {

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
  final String foto;
  final double? altura;
  final bool isFavourite;

  const Player({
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
    required this.foto,
    required this.altura,
    required this.isFavourite,
  });

  Player copyWith({bool? isFavourite}) {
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
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }
}