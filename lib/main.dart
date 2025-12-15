import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/core/preferences/app_preferences.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/local/player_dao.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/remote/player_service.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/repositories/player_repository_impl.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_bloc.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/blocs/favourites/favorites_event.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/presentation/pages/home_page.dart';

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