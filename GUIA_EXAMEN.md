# 📘 Guía Rápida — Implementación Flutter con BLoC + Repository + SQLite/Drift

> **Objetivo:** Soporte técnico paso a paso para implementar proyectos Flutter durante exámenes, usando patrón **BLoC**, **Repository**, **SQLite/Drift**, y **SharedPreferences**.

---

## 📂 Estructura de carpetas recomendada (`lib/`)

```
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   └── database_constants.dart    # Nombres de tablas, versiones DB
│   ├── database/
│   │   └── app_database.dart          # Singleton DB (sqflite) o Drift config
│   ├── enums/
│   └── preferences/
│       └── app_preferences.dart       # SharedPreferences helper
├── data/
│   ├── local/
│   │   ├── player_dao.dart            # Data Access Object (SQLite CRUD)
│   │   └── player_entity.dart         # Modelo local (toMap/fromMap)
│   ├── remote/
│   │   ├── player_dto.dart            # Data Transfer Object (JSON)
│   │   └── player_service.dart        # HTTP service (API calls)
│   └── repositories/
│       └── player_repository_impl.dart # Implementación del repo
├── domain/
│   ├── model/
│   │   └── player.dart                # Modelo de negocio (domain)
│   └── repositories/
│       └── player_repository.dart     # Interfaz del repositorio
└── presentation/
    ├── blocs/
    │   ├── search/
    │   │   ├── search_bloc.dart
    │   │   ├── search_event.dart
    │   │   └── search_state.dart
    │   └── favorites/
    │       ├── favorites_bloc.dart
    │       ├── favorites_event.dart
    │       └── favorites_state.dart
    ├── pages/
    │   ├── home_page.dart
    │   ├── search_players_page.dart
    │   └── favorites_page.dart
    └── widgets/
        └── player_list_tile.dart      # Widget reutilizable
```

---

## 🚀 Paso a paso — Implementación completa

### 1️⃣ Configurar dependencias (`pubspec.yaml`)

```yaml
dependencies:
  flutter:
    sdk: flutter
  # HTTP
  http: ^1.1.0
  # State management
  flutter_bloc: ^8.1.3
  # Database (elige una)
  sqflite: ^2.3.0
  path: ^1.8.3
  # O usar Drift (más type-safe)
  # drift: ^2.20.3
  # sqlite3_flutter_libs: ^0.5.0
  # Preferences
  shared_preferences: ^2.0.15

dev_dependencies:
  flutter_test:
    sdk: flutter
  # drift_dev: ^2.29.0 # si usas Drift
  # build_runner: ^2.4.6

# Assets
flutter:
  assets:
    - assets/
```

Comando:
```bash
flutter pub get
```

---

### 2️⃣ Core — Database (SQLite con sqflite)

#### `lib/core/constants/database_constants.dart`
```dart
class DatabaseConstants {
  static const String databaseName = 'appgame.db';
  static const int version = 1;
  static const String playersTableName = 'players';
}
```

#### `lib/core/database/app_database.dart`
```dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../constants/database_constants.dart';

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  factory AppDatabase() => _instance;
  AppDatabase._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), DatabaseConstants.databaseName);
    return openDatabase(
      path,
      version: DatabaseConstants.version,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE ${DatabaseConstants.playersTableName} (
          id TEXT PRIMARY KEY,
          nombre TEXT,
          pais TEXT,
          edad INTEGER,
          posicion TEXT,
          peso INTEGER,
          goles_seleccion INTEGER,
          partidos_seleccion INTEGER,
          mundiales_jugados INTEGER,
          numero_camiseta INTEGER
        )
        ''');
      },
    );
  }
}
```

> **Nota:** Si hay errores al crear la tabla, desinstala la app o incrementa `version` y agrega `onUpgrade`.

---

### 3️⃣ Core — SharedPreferences

#### `lib/core/preferences/app_preferences.dart`
```dart
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const _selectedCountKey = 'selected_count';

  Future<int> getSelectedCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_selectedCountKey) ?? 0;
  }

  Future<void> incrementSelectedCount() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_selectedCountKey) ?? 0;
    await prefs.setInt(_selectedCountKey, current + 1);
  }

  Future<void> decrementSelectedCount() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_selectedCountKey) ?? 0;
    final next = current > 0 ? current - 1 : 0;
    await prefs.setInt(_selectedCountKey, next);
  }
}
```

---

### 4️⃣ Data Layer — Local (SQLite)

#### `lib/data/local/player_entity.dart`
```dart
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
      id: map['id'],
      nombre: map['nombre'],
      pais: map['pais'],
      edad: map['edad'],
      posicion: map['posicion'],
      peso: map['peso'],
      golesSeleccion: map['goles_seleccion'],
      partidosSeleccion: map['partidos_seleccion'],
      mundialesJugados: map['mundiales_jugados'],
      numeroCamiseta: map['numero_camiseta'],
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

  Player toDomain({bool isFavourite = true}) {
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
      isFavourite: isFavourite,
    );
  }
}
```

#### `lib/data/local/player_dao.dart`
```dart
import '../local/player_entity.dart';
import '../../core/database/app_database.dart';
import '../../core/constants/database_constants.dart';

class PlayerDao {
  Future<void> insert(PlayerEntity entity) async {
    final db = await AppDatabase().database;
    await db.insert(DatabaseConstants.playersTableName, entity.toMap());
  }

  Future<void> update(PlayerEntity entity) async {
    final db = await AppDatabase().database;
    await db.update(
      DatabaseConstants.playersTableName,
      entity.toMap(),
      where: 'id = ?',
      whereArgs: [entity.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await AppDatabase().database;
    await db.delete(
      DatabaseConstants.playersTableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<String>> fetchAllPlayersIds() async {
    final db = await AppDatabase().database;
    final result = await db.query(DatabaseConstants.playersTableName, columns: ['id']);
    return result.map((e) => e['id'] as String).toList();
  }

  Future<List<PlayerEntity>> fetchAll() async {
    final db = await AppDatabase().database;
    final result = await db.query(DatabaseConstants.playersTableName);
    return result.map((e) => PlayerEntity.fromMap(e)).toList();
  }
}
```

---

### 5️⃣ Data Layer — Remote (HTTP API)

#### `lib/data/remote/player_dto.dart`
```dart
import '../../domain/model/player.dart';

class PlayerDto {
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

  const PlayerDto({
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
    this.altura,
  });

  factory PlayerDto.fromJson(Map<String, dynamic> json) {
    return PlayerDto(
      id: json['id'],
      nombre: json['nombre'],
      pais: json['pais'],
      edad: json['edad'],
      posicion: json['posicion'],
      peso: json['peso'],
      golesSeleccion: json['goles_seleccion'],
      partidosSeleccion: json['partidos_seleccion'],
      mundialesJugados: json['mundiales_jugados'],
      numeroCamiseta: json['numero_camiseta'],
      foto: json['foto'] ?? '',
      altura: (json['altura'] as num?)?.toDouble(),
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
      isFavourite: false,
      foto: foto,
      altura: altura,
    );
  }
}
```

#### `lib/data/remote/player_service.dart`
```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'player_dto.dart';

class PlayerService {
  static const String _baseUrl = 'https://tu-api.com/api';

  Future<List<PlayerDto>> getPlayersByPosition(String position) async {
    final url = Uri.parse('$_baseUrl/jugadores?posicion=$position');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => PlayerDto.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar jugadores: ${response.statusCode}');
    }
  }
}
```

---

### 6️⃣ Domain Layer

#### `lib/domain/model/player.dart`
```dart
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
  final bool isFavourite;
  final String foto;
  final double? altura;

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
    required this.isFavourite,
    this.foto = '',
    this.altura,
  });

  Player copyWith({
    bool? isFavourite,
    String? nombre,
    String? posicion,
  }) {
    return Player(
      id: id,
      nombre: nombre ?? this.nombre,
      pais: pais,
      edad: edad,
      posicion: posicion ?? this.posicion,
      peso: peso,
      golesSeleccion: golesSeleccion,
      partidosSeleccion: partidosSeleccion,
      mundialesJugados: mundialesJugados,
      numeroCamiseta: numeroCamiseta,
      isFavourite: isFavourite ?? this.isFavourite,
      foto: foto,
      altura: altura,
    );
  }
}
```

#### `lib/domain/repositories/player_repository.dart`
```dart
import '../model/player.dart';

abstract class PlayerRepository {
  Future<List<Player>> getPlayersByPosition(String position);
  Future<void> toggleFavorite(Player player);
  Future<List<Player>> getFavorites();
  Future<void> updatePlayer(Player player);
  Future<int> getSelectedCount();
}
```

---

### 7️⃣ Data Layer — Repository Implementation

#### `lib/data/repositories/player_repository_impl.dart`
```dart
import '../../domain/model/player.dart';
import '../../domain/repositories/player_repository.dart';
import '../local/player_dao.dart';
import '../local/player_entity.dart';
import '../remote/player_service.dart';
import '../../core/preferences/app_preferences.dart';

class PlayerRepositoryImpl implements PlayerRepository {
  final PlayerDao dao;
  final PlayerService service;
  final AppPreferences prefs;

  PlayerRepositoryImpl(this.dao, this.service, [AppPreferences? preferences])
      : prefs = preferences ?? AppPreferences();

  @override
  Future<List<Player>> getPlayersByPosition(String position) async {
    final dtos = await service.getPlayersByPosition(position);
    final ids = await dao.fetchAllPlayersIds();
    return dtos.map((dto) {
      final player = dto.toDomain();
      return player.copyWith(isFavourite: ids.contains(player.id));
    }).toList();
  }

  @override
  Future<void> toggleFavorite(Player player) async {
    if (player.isFavourite) {
      await dao.delete(player.id);
      await prefs.decrementSelectedCount();
    } else {
      final entity = PlayerEntity.fromDomain(player);
      await dao.insert(entity);
      await prefs.incrementSelectedCount();
    }
  }

  @override
  Future<List<Player>> getFavorites() async {
    final entities = await dao.fetchAll();
    return entities.map((e) => e.toDomain()).toList();
  }

  @override
  Future<void> updatePlayer(Player player) {
    final entity = PlayerEntity.fromDomain(player);
    return dao.update(entity);
  }

  @override
  Future<int> getSelectedCount() {
    return prefs.getSelectedCount();
  }
}
```

---

### 8️⃣ Presentation — BLoC (Search)

#### `lib/presentation/blocs/search/search_event.dart`
```dart
import '../../../domain/model/player.dart';

abstract class SearchEvent {}

class SearchPlayers extends SearchEvent {
  final String position;
  SearchPlayers(this.position);
}

class ToggleFavFromSearch extends SearchEvent {
  final Player player;
  ToggleFavFromSearch(this.player);
}
```

#### `lib/presentation/blocs/search/search_state.dart`
```dart
import '../../../domain/model/player.dart';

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
```

#### `lib/presentation/blocs/search/search_bloc.dart`
```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'search_event.dart';
import 'search_state.dart';
import '../../../domain/repositories/player_repository.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final PlayerRepository repository;

  SearchBloc(this.repository) : super(SearchInitial()) {
    on<SearchPlayers>((event, emit) async {
      emit(SearchLoading());
      try {
        final list = await repository.getPlayersByPosition(event.position);
        emit(SearchLoaded(list));
      } catch (e) {
        emit(SearchError(e.toString()));
      }
    });

    on<ToggleFavFromSearch>((event, emit) async {
      try {
        await repository.toggleFavorite(event.player);
        if (state is SearchLoaded) {
          final current = (state as SearchLoaded).players;
          final updated = current
              .map((p) => p.id == event.player.id ? p.copyWith(isFavourite: !p.isFavourite) : p)
              .toList();
          emit(SearchLoaded(updated));
        }
      } catch (_) {}
    });
  }
}
```

---

### 9️⃣ Presentation — BLoC (Favorites)

#### `lib/presentation/blocs/favorites/favorites_event.dart`
```dart
import '../../../domain/model/player.dart';

abstract class FavoritesEvent {}
class LoadFavorites extends FavoritesEvent {}
class RemoveFavorite extends FavoritesEvent {
  final Player player;
  RemoveFavorite(this.player);
}
class EditFavorite extends FavoritesEvent {
  final Player player;
  EditFavorite(this.player);
}
```

#### `lib/presentation/blocs/favorites/favorites_state.dart`
```dart
import '../../../domain/model/player.dart';

abstract class FavoritesState {}
class FavoritesInitial extends FavoritesState {}
class FavoritesLoading extends FavoritesState {}
class FavoritesLoaded extends FavoritesState {
  final List<Player> favorites;
  final int selectedCount;
  FavoritesLoaded(this.favorites, this.selectedCount);
}
class FavoritesError extends FavoritesState {
  final String message;
  FavoritesError(this.message);
}
```

#### `lib/presentation/blocs/favorites/favorites_bloc.dart`
```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'favorites_event.dart';
import 'favorites_state.dart';
import '../../../domain/repositories/player_repository.dart';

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
```

---

### 🔟 Presentation — Pages

#### `lib/main.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/blocs/favorites/favorites_bloc.dart';
import 'presentation/blocs/favorites/favorites_event.dart';
import 'data/local/player_dao.dart';
import 'data/remote/player_service.dart';
import 'data/repositories/player_repository_impl.dart';
import 'core/preferences/app_preferences.dart';

void main() {
  final repo = PlayerRepositoryImpl(PlayerDao(), PlayerService(), AppPreferences());
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<FavoritesBloc>(
          create: (_) => FavoritesBloc(repo)..add(LoadFavorites()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UPC Players',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: const HomePage(),
    );
  }
}
```

#### `lib/presentation/pages/home_page.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/favorites/favorites_bloc.dart';
import '../blocs/favorites/favorites_event.dart';
import '../blocs/favorites/favorites_state.dart';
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
                const FlutterLogo(size: 160),
                const SizedBox(height: 16),
                const Text('UPC Players', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          BlocBuilder<FavoritesBloc, FavoritesState>(
            builder: (context, state) {
              final count = (state is FavoritesLoaded) ? state.selectedCount : 0;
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
                  label: const Text('Buscar jugadores', maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesPage()))
                      .then((_) => context.read<FavoritesBloc>().add(LoadFavorites())),
                  icon: const Icon(Icons.favorite),
                  label: const Text('Seleccionados', maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

#### `lib/presentation/pages/search_players_page.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/search/search_bloc.dart';
import '../blocs/search/search_event.dart';
import '../blocs/search/search_state.dart';
import '../blocs/favorites/favorites_bloc.dart';
import '../blocs/favorites/favorites_event.dart';
import '../../data/local/player_dao.dart';
import '../../data/remote/player_service.dart';
import '../../data/repositories/player_repository_impl.dart';
import '../../domain/model/player.dart';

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
    context.read<FavoritesBloc>().add(LoadFavorites());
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
                          return Card(
                            child: ListTile(
                              leading: p.foto.isNotEmpty
                                  ? Image.network(p.foto, width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.person))
                                  : const Icon(Icons.person),
                              title: Text(p.nombre),
                              subtitle: Text('${p.pais} • ${p.posicion}'),
                              trailing: IconButton(
                                onPressed: () => _toggle(p),
                                icon: Icon(p.isFavourite ? Icons.check_box : Icons.person_add, color: p.isFavourite ? Colors.green : null),
                              ),
                            ),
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
```

#### `lib/presentation/pages/favorites_page.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/favorites/favorites_bloc.dart';
import '../blocs/favorites/favorites_event.dart';
import '../blocs/favorites/favorites_state.dart';
import '../../data/local/player_dao.dart';
import '../../data/remote/player_service.dart';
import '../../data/repositories/player_repository_impl.dart';
import '../../domain/model/player.dart';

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
    final posicionCtrl = TextEditingController(text: p.posicion);

    final result = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Editar jugador'),
        content: TextField(controller: posicionCtrl, decoration: const InputDecoration(labelText: 'Posición')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Guardar')),
        ],
      ),
    );

    if (result == true) {
      final updated = p.copyWith(posicion: posicionCtrl.text.trim());
      _bloc.add(EditFavorite(updated));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        appBar: AppBar(title: const Text('Seleccionados')),
        body: BlocBuilder<FavoritesBloc, FavoritesState>(
          builder: (context, state) {
            if (state is FavoritesLoading) return const Center(child: CircularProgressIndicator());
            if (state is FavoritesError) return Center(child: Text(state.message));
            if (state is FavoritesLoaded) {
              final favs = state.favorites;
              if (favs.isEmpty) return const Center(child: Text('No hay jugadores seleccionados'));
              return ListView.builder(
                itemCount: favs.length + 1,
                itemBuilder: (context, i) {
                  if (i < favs.length) {
                    final p = favs[i];
                    return Card(
                      child: ListTile(
                        title: Text(p.nombre),
                        subtitle: Text('${p.pais} • ${p.posicion}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(onPressed: () => _edit(p), icon: const Icon(Icons.edit)),
                            IconButton(onPressed: () => _bloc.add(RemoveFavorite(p)), icon: const Icon(Icons.delete)),
                          ],
                        ),
                      ),
                    );
                  } else {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Center(child: Text('Cantidad en preferencia: ${state.selectedCount}', style: const TextStyle(fontWeight: FontWeight.bold))),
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
```

---

## 🧪 Cómo probar

```bash
flutter pub get
flutter analyze
flutter run
```

- Ve a **Buscar jugadores**: ingresa posición → verás lista con icono de seleccionar.  
- Pulsa icono → se guarda en SQLite y el contador en SharedPreferences se incrementa.  
- Ve a **Seleccionados**: verás los jugadores guardados, con editar/eliminar y el footer con la preferencia.  
- Edita la posición → se actualiza en SQLite.  
- Elimina un jugador → se borra de SQLite y la preferencia se decrementa.

---

## 📌 Tips para el examen

1. **Estructura primero:** Crea todas las carpetas (`core`, `data`, `domain`, `presentation`) antes de escribir código.  
2. **Database constantes:** Usa `database_constants.dart` desde el inicio para evitar hardcodear nombres.  
3. **DTO vs Entity vs Domain:** Recuerda que DTO viene de la API, Entity va a SQLite, y Domain es lo que usa la UI.  
4. **BLoC pattern:** Siempre separa Event, State y Bloc en 3 archivos.  
5. **Repository:** La interfaz en `domain/`, la implementación en `data/`.  
6. **SharedPreferences:** Encapsularlo en un helper (`AppPreferences`) evita duplicar código.  
7. **Provider global:** Usa `MultiBlocProvider` en `main.dart` para BLoCs que se usan en varias pantallas (ej. `FavoritesBloc`).  
8. **Hot Restart:** Si cambias assets o BDs, usa Hot Restart (no solo Hot Reload).  
9. **Desinstalar app:** Si la DB no se actualiza, desinstala la app del emulador para forzar recreación.  
10. **Drift alternativa:** Si te piden Drift en lugar de sqflite, sigue la misma estructura pero usa archivos `.drift` y genera código con `build_runner`.

---

## ✅ Checklist antes de entregar

- [ ] Estructura de carpetas correcta (`core`, `data`, `domain`, `presentation`).  
- [ ] BLoC para cada vista principal (Search, Favorites).  
- [ ] Patrón Repository implementado (interfaz + implementación).  
- [ ] SQLite/Drift configurado y funcionando (CRUD completo).  
- [ ] SharedPreferences para contador simple.  
- [ ] Material Design aplicado (Card, ListTile, AppBar, ElevatedButton).  
- [ ] Stateless y Stateful widgets usados correctamente.  
- [ ] Navegación entre vistas funcional.  
- [ ] Sin errores en `flutter analyze`.  
- [ ] App probada en emulador/dispositivo.

---

**¡Éxito en tu examen! 🚀**

> Documento generado para soporte durante examen — UPC Pre 2025-2
