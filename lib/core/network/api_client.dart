import 'package:app_mantenimiento/core/network/api_config.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Crea el cliente HTTP de toda la app. Se configura una sola vez, aquí.
/// Los parámetros existen para poder probarlo contra un servidor de prueba.
Dio crearDio({
  String? baseUrl,
  Future<String?> Function()? leerToken,
  void Function()? onNoAutorizado,
  Duration? receiveTimeout,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl ?? ApiConfig.baseUrl,
      // Render gratis "duerme" la API: la primera petición puede tardar
      // cerca de un minuto, así que los tiempos de espera son largos.
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: receiveTimeout ?? const Duration(seconds: 90),
      headers: {'Accept': 'application/json'},
    ),
  );

  // Un interceptor se ejecuta en TODAS las peticiones: aquí se agrega el token.
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        try {
          final jwt = await leerToken?.call();
          if (jwt != null && jwt.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $jwt';
          }
        } catch (_) {}
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) onNoAutorizado?.call;
        handler.next(error);
      },
    ),
  );

  // Registro en la consola solo en desarrollo. Sin cabeceras: ahí va el token.
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        requestBody: true,
        responseHeader: false,
        responseBody: false,
        logPrint: (o) => debugPrint('[dio] $o'),
      ),
    );
  }
  return dio;
}
