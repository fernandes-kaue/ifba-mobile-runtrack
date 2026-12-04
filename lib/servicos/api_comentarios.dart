import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:runtrack/servicos/api_config.dart';

class ApiComentarios {
  static Future<List<dynamic>> buscarComentarios(int idTreino) async {
    final uri = Uri.parse('${ApiConfig.urlComentarios}/comentarios').replace(
      queryParameters: {'workoutId': idTreino.toString()},
    );

    final resposta = await http.get(uri).timeout(const Duration(seconds: 5));
    if (resposta.statusCode == 200) {
      final decoded = json.decode(utf8.decode(resposta.bodyBytes));
      return decoded['comentarios'] as List<dynamic>;
    } else {
      throw Exception('Falha ao carregar comentários: ${resposta.statusCode}');
    }
  }

  static Future<dynamic> cadastrarComentario(
    Map<String, dynamic> comentario,
  ) async {
    final uri = Uri.parse('${ApiConfig.urlComentarios}/comentarios');
    final resposta = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(comentario),
    ).timeout(const Duration(seconds: 5));

    if (resposta.statusCode == 201) {
      final decoded = json.decode(utf8.decode(resposta.bodyBytes));
      return decoded['comentario'];
    } else {
      throw Exception('Falha ao cadastrar comentário: ${resposta.statusCode}');
    }
  }

  static Future<bool> excluirComentario(int idComentario, String email) async {
    final uri = Uri.parse('${ApiConfig.urlComentarios}/comentarios/$idComentario');
    final resposta = await http.delete(
      uri,
      headers: {'X-User-Email': email},
    ).timeout(const Duration(seconds: 5));

    if (resposta.statusCode == 200) {
      return true;
    } else {
      throw Exception('Falha ao excluir comentário: ${resposta.statusCode}');
    }
  }
}

