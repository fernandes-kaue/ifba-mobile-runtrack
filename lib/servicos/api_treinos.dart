import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:runtrack/servicos/api_config.dart';

class ApiTreinos {
  static Future<Map<String, dynamic>> buscarTreinosPaginados({
    int pagina = 1,
    int tamanho = 4,
    String busca = '',
  }) async {
    final uri = Uri.parse('${ApiConfig.urlTreinos}/treinos').replace(
      queryParameters: {
        'pagina': pagina.toString(),
        'tamanho': tamanho.toString(),
        if (busca.isNotEmpty) 'busca': busca,
      },
    );

    final resposta = await http.get(uri).timeout(const Duration(seconds: 5));
    if (resposta.statusCode == 200) {
      final decoded = json.decode(utf8.decode(resposta.bodyBytes));
      return decoded as Map<String, dynamic>;
    } else {
      throw Exception('Falha ao carregar treinos: ${resposta.statusCode}');
    }
  }

  static Future<dynamic> buscarTreinoPorId(int id) async {
    final uri = Uri.parse('${ApiConfig.urlTreinos}/treinos/$id');
    final resposta = await http.get(uri).timeout(const Duration(seconds: 5));
    if (resposta.statusCode == 200) {
      return json.decode(utf8.decode(resposta.bodyBytes));
    } else {
      throw Exception('Treino $id não encontrado');
    }
  }

  static Future<dynamic> cadastrarTreino(Map<String, dynamic> treino) async {
    final uri = Uri.parse('${ApiConfig.urlTreinos}/treinos');
    final resposta = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(treino),
    ).timeout(const Duration(seconds: 5));

    if (resposta.statusCode == 201) {
      final decoded = json.decode(utf8.decode(resposta.bodyBytes));
      return decoded['treino'];
    } else {
      throw Exception('Falha ao cadastrar treino: ${resposta.statusCode}');
    }
  }

  static Future<int> curtirTreino(int id, bool curtiu) async {
    final uri = Uri.parse('${ApiConfig.urlTreinos}/treinos/$id/curtir');
    final resposta = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'curtiu': curtiu}),
    ).timeout(const Duration(seconds: 5));

    if (resposta.statusCode == 200) {
      final decoded = json.decode(utf8.decode(resposta.bodyBytes));
      return decoded['likes'] as int;
    } else {
      throw Exception('Falha ao curtir treino: ${resposta.statusCode}');
    }
  }
}

