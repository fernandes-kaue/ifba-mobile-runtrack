import 'package:flutter_test/flutter_test.dart';
import 'package:runtrack/servicos/api_config.dart';

void main() {
  group('ApiConfig', () {
    test('Configuracoes de endpoint e portas estao corretas', () {
      expect(ApiConfig.urlTreinos, contains(':5051'));
      expect(ApiConfig.urlComentarios, contains(':5052'));
      expect(ApiConfig.urlArquivos, contains(':5053'));
    });
  });
}

