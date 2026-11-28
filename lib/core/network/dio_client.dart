import 'package:dio/dio.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';

class DioClient {
  DioClient._();

  /// [onUnauthorized] runs once when the server answers 401 for a logged-in
  /// request (token expired or revoked). The saved session is already
  /// cleared when it runs.
  static Dio create(
    TokenStorage tokenStorage, {
    required void Function() onUnauthorized,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {'Accept': 'application/json'},
      ),
    );

    var isEndingSession = false;

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },

        // The API sometimes answers HTTP 200 with {"ok": false, "error": "..."}.
        // Turn that into an error so every datasource handles it the same way.
        onResponse: (response, handler) {
          final data = response.data;
          if (data is Map && data['ok'] == false) {
            handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                response: response,
                type: DioExceptionType.badResponse,
              ),
              true,
            );
            return;
          }
          handler.next(response);
        },

        onError: (error, handler) async {
          final isLoginRequest =
              error.requestOptions.path == ApiConstants.login;

          if (error.response?.statusCode == 401 &&
              !isLoginRequest &&
              !isEndingSession) {
            isEndingSession = true;
            try {
              // Only end the session once, even if several requests fail.
              final token = await tokenStorage.readToken();
              if (token != null) {
                await tokenStorage.clearToken();
                onUnauthorized();
              }
            } finally {
              isEndingSession = false;
            }
          }
          handler.next(error);
        },
      ),
    );

    return dio;
  }
}
