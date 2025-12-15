import 'package:upc_pre_202520_1acc0238_eb_1813/core/constants/api_constants.dart';
import 'package:upc_pre_202520_1acc0238_eb_1813/data/remote/player_dto.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

class PlayerService {
  Future<List<PlayerDto>> getPlayersByPosition(String position) async {
    final Uri uri = Uri.parse(ApiConstants.baseUrl).replace(
        path: ApiConstants.playersEndpoint,
        queryParameters: {'posicion': position}
    );

    try {
      final response = await http.get(uri);
      if(response.statusCode == HttpStatus.ok) {
        final List<dynamic> json = jsonDecode(response.body);
        return json.map((e) => PlayerDto.fromJson(e)).toList();
      }
      return Future.error('Request failed with status: ${response.statusCode}');
    } catch (e) {
      return Future.error('Exception: $e');
    }
  }
}