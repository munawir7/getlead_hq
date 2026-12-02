import 'package:dio/dio.dart';
import 'package:getlead_hq/core/constants/api_constants.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';

class DioClient {
  DioClient._();

  /// Put `{DioClient.keepSessionOn401: true}` in a request's `extra` when a
  /// 401 from it must NOT log the user out (for example a web route that may
  /// not accept the app token yet).
  static const String keepSessionOn401 = 'keepSessionOn401';

  /// HTTPS to the Getlead HQ host only.
  static bool isTrustedUri(Uri uri) =>
      uri.scheme == 'https' && uri.host == ApiConstants.trustedHost;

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
        sendTimeout: ApiConstants.sendTimeout,
        headers: {'Accept': 'application/json'},
        // Never follow a redirect to another site with the token attached.
        followRedirects: false,
      ),
    );

    var isEndingSession = false;

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // The token is only ever sent over HTTPS to the Getlead HQ server,
          // even if a full URL to another site is passed by mistake.
          if (isTrustedUri(options.uri)) {
            final token = await tokenStorage.readToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          } else {
            options.headers.remove('Authorization');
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
          final keepSession =
              error.requestOptions.extra[keepSessionOn401] == true;

          if (error.response?.statusCode == 401 && 
              !isLoginRequest &&
              !keepSession &&
              !isEndingSession) {
            isEndingSession = true;
            try {
              // Only end the session once, even if several requests fail.
              final token = await tokenStorage.readToken();
              if (token != null) {
                await tokenStorage.clearToken();
                onUnauthorized();
              }
            } catch (_) {
              // Ending the session must never hide the original error.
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
