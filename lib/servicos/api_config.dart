import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get host {
    if (kIsWeb) return 'localhost';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return '10.0.2.2';
    }
    return '127.0.0.1';
  }

  static String get urlTreinos => 'http://$host:5051';
  static String get urlComentarios => 'http://$host:5052';
  static String get urlArquivos => 'http://$host:5053';
}

