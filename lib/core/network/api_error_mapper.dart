import 'dart:io';

import 'package:dio/dio.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/l10n/price_format.dart';

enum ApiErrorCategory {
  connection,
  server,
  business,
}

class MappedApiError {
  const MappedApiError({
    required this.category,
    required this.message,
  });

  final ApiErrorCategory category;
  final String message;
}

class ApiErrorMapper {
  static String fromException(Object error) => map(error).message;

  static MappedApiError map(Object error) {
    if (error is DioException) {
      return _fromDio(error);
    }
    if (_looksLikeConnectionIssue(error)) {
      return MappedApiError(
        category: ApiErrorCategory.connection,
        message: _s('error_connection'),
      );
    }
    if (error is Exception) {
      return MappedApiError(
        category: ApiErrorCategory.business,
        message: _s('error_generic'),
      );
    }
    return MappedApiError(
      category: ApiErrorCategory.business,
      message: _s('error_generic'),
    );
  }

  static bool isConnectionError(Object error) =>
      map(error).category == ApiErrorCategory.connection;

  static String _s(String key, {Map<String, String>? params}) {
    try {
      return AppStrings.I.get(key, params: params);
    } catch (_) {
      return key;
    }
  }

  static MappedApiError _fromDio(DioException error) {
    if (_isConnectionDio(error)) {
      return MappedApiError(
        category: ApiErrorCategory.connection,
        message: _s('error_connection'),
      );
    }

    final status = error.response?.statusCode;
    final path = error.requestOptions.path;
    final message = _extractMessage(error.response?.data, path: path);

    if (status == 401) {
      return MappedApiError(
        category: ApiErrorCategory.business,
        message: _translate401(message, path: path),
      );
    }
    if (status == 400 || status == 422) {
      // `message` may already be translated: match on the backend's own text first.
      final data = error.response?.data;
      String? raw;
      if (data is Map) {
        final nested = data['error'];
        final text = nested is Map ? nested['message'] : data['detail'];
        if (text is String) raw = text;
      }
      final localized = _localizeKnownMessage(raw) ??
          _localizeKnownMessage(message) ??
          _translate422(error.response?.data, path: path);
      return MappedApiError(
        category: ApiErrorCategory.business,
        message: localized ?? _s('error_invalid_data'),
      );
    }
    if (status == 403) {
      return MappedApiError(
        category: ApiErrorCategory.business,
        message: _translate403(message),
      );
    }
    if (status == 402) {
      return MappedApiError(
        category: ApiErrorCategory.business,
        message: _translatePlafond(error.response?.data),
      );
    }
    if (status == 404) {
      return MappedApiError(
        category: ApiErrorCategory.business,
        message: _localizeKnownMessage(message) ?? _s('error_not_found'),
      );
    }
    if (status != null && status >= 500) {
      return MappedApiError(
        category: ApiErrorCategory.server,
        message: _s('error_server'),
      );
    }

    final localized = _localizeKnownMessage(message);
    if (localized != null) {
      return MappedApiError(
        category: ApiErrorCategory.business,
        message: localized,
      );
    }

    return MappedApiError(
      category: ApiErrorCategory.business,
      message: _s('error_generic'),
    );
  }

  static bool _isConnectionDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.unknown:
        return _looksLikeConnectionIssue(error.error ?? error);
      default:
        return false;
    }
  }

  static bool _looksLikeConnectionIssue(Object error) {
    if (error is SocketException) return true;
    final text = error.toString().toLowerCase();
    return text.contains('socketexception') ||
        text.contains('failed host lookup') ||
        text.contains('network is unreachable') ||
        text.contains('connection refused') ||
        text.contains('connection reset') ||
        text.contains('connection timed out') ||
        text.contains('no address associated with hostname') ||
        text.contains('network error');
  }

  static bool _isUserFacingMessage(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('exception') ||
        lower.contains('traceback') ||
        lower.contains('sqlalchemy') ||
        lower.contains('internal server') ||
        lower.contains('undefined') ||
        lower.contains('null') && lower.contains('pointer')) {
      return false;
    }
    return message.length <= 180;
  }

  static String? _translate422(dynamic data, {String? path}) {
    if (data is! Map<String, dynamic>) return null;

    final isLogin = path != null && path.contains('/auth/login');

    final fields = data['fields'] as List? ??
        (data['error'] is Map ? (data['error'] as Map)['fields'] as List? : null);
    if (fields != null && fields.isNotEmpty) {
      final first = fields.first;
      if (first is Map) {
        final field = first['field']?.toString() ?? '';
        final msg = first['message']?.toString() ?? '';

        if (msg.contains('special-use') || msg.contains('.test')) {
          return _s('error_domain_test');
        }
        // Login is user_login-based — never show "format email" on /auth/login.
        if (isLogin &&
            (field == 'email' ||
                field == 'matricule' ||
                field == 'user_login' ||
                field == 'login')) {
          return (field == 'matricule' ||
                  field == 'user_login' ||
                  field == 'login')
              ? _s('error_invalid_matricule')
              : _s('error_login_failed');
        }
        if (field == 'email') {
          return _s('error_invalid_email');
        }
        if (field == 'matricule' ||
            field == 'user_login' ||
            field == 'login') {
          return _s('error_invalid_matricule');
        }
        if (field == 'password') {
          return _s('error_invalid_password');
        }
        if (msg.isNotEmpty && _isUserFacingMessage(msg)) {
          return _localizeKnownMessage(msg) ?? _sanitizeLoginWording(msg);
        }
      }
    }

    // FastAPI default: detail: [{ loc: ["body","email"], msg: "..." }]
    final detail = data['detail'];
    if (detail is List && detail.isNotEmpty) {
      final first = detail.first;
      if (first is Map) {
        final loc = first['loc'];
        final msg = first['msg']?.toString() ?? '';
        final locStr = loc is List ? loc.map((e) => e.toString()).join('.') : '';
        if (isLogin &&
            (locStr.contains('email') ||
                msg.toLowerCase().contains('email'))) {
          return _s('error_login_failed');
        }
        if (locStr.contains('matricule') ||
            locStr.contains('user_login') ||
            locStr.endsWith('.login') ||
            locStr == 'login' ||
            locStr.contains('body.login')) {
          return _s('error_invalid_matricule');
        }
        if (locStr.contains('email') || msg.toLowerCase().contains('email')) {
          return _s('error_invalid_email');
        }
        if (msg.isNotEmpty && _isUserFacingMessage(msg)) {
          return _localizeKnownMessage(msg) ?? _sanitizeLoginWording(msg);
        }
      }
    }

    return null;
  }

  static String? _extractMessage(dynamic data, {String? path}) {
    if (data is! Map<String, dynamic>) return null;

    final fieldsMsg = _translate422(data, path: path);
    if (fieldsMsg != null) return fieldsMsg;

    final error = data['error'];
    if (error is Map<String, dynamic>) {
      final msg = error['message'];
      if (msg is String && msg.isNotEmpty && _isUserFacingMessage(msg)) {
        return _localizeKnownMessage(msg) ?? _sanitizeLoginWording(msg);
      }
    }

    final detail = data['detail'];
    if (detail is String && detail.isNotEmpty && _isUserFacingMessage(detail)) {
      return _localizeKnownMessage(detail) ?? _sanitizeLoginWording(detail);
    }
    if (detail is List && detail.isNotEmpty) {
      final first = detail.first;
      if (first is Map && first['msg'] is String) {
        final msg = first['msg'] as String;
        if (_isUserFacingMessage(msg)) {
          return _localizeKnownMessage(msg) ?? _sanitizeLoginWording(msg);
        }
      }
    }

    final message = data['message'];
    if (message is String && message.isNotEmpty && _isUserFacingMessage(message)) {
      return _localizeKnownMessage(message) ?? _sanitizeLoginWording(message);
    }

    return null;
  }

  static String _translate403(String? backendMessage) {
    final msg = (backendMessage ?? '').toLowerCase();
    if (msg.contains('buyer') || msg.contains('acheteur')) {
      return _s('error_buyer_only_login');
    }
    return _s('error_access_denied');
  }

  static String _translatePlafond(dynamic data) {
    if (data is Map<String, dynamic>) {
      final detail = data['detail'];
      if (detail is Map<String, dynamic>) {
        final available = detail['available'];
        if (available is num) {
          return _s(
            'error_plafond_exceeded_remaining',
            params: {'amount': PriceFormat.dh(available.toDouble())},
          );
        }
      }
    }
    return _s('error_plafond_exceeded');
  }

  static String _translate401(String? backendMessage, {String? path}) {
    final localized = _localizeKnownMessage(backendMessage);
    if (localized != null) return localized;

    final msg = (backendMessage ?? '').toLowerCase();
    final isReset = path != null && path.contains('reset-password');
    if (isReset && (msg.contains('token') || msg.contains('reset'))) {
      return _s('error_reset_token_invalid');
    }
    if (msg.contains('current password')) {
      return _s('error_wrong_password');
    }
    if (msg.contains('invalid email or password') ||
        msg.contains('invalid matricule or password') ||
        msg.contains('invalid login or password') ||
        msg.contains('invalid user_login') ||
        msg.contains('incorrect') ||
        msg.contains('invalid')) {
      return _s('error_login_failed');
    }
    if (msg.contains('disabled') || msg.contains('inactive')) {
      return _s('error_account_disabled');
    }
    return _s('error_login_failed');
  }

  /// Map known English/API messages to localized app strings — never show raw EN.
  static String? _localizeKnownMessage(String? backendMessage) {
    if (backendMessage == null || backendMessage.isEmpty) return null;
    final msg = backendMessage.toLowerCase();

    if (msg.contains('invalid or expired reset token') ||
        msg.contains('expired reset token') ||
        msg.contains('invalid reset token') ||
        (msg.contains('reset') && msg.contains('token') &&
            (msg.contains('invalid') || msg.contains('expired'))) ||
        (msg.contains('token') &&
            (msg.contains('expired') || msg.contains('invalid')) &&
            msg.contains('reset'))) {
      return _s('error_reset_token_invalid');
    }
    if (msg.contains('current password')) {
      return _s('error_wrong_password');
    }
    if (msg.contains('invalid email or password') ||
        msg.contains('invalid matricule or password') ||
        msg.contains('invalid login or password')) {
      return _s('error_login_failed');
    }
    if (msg.contains('disabled') || msg.contains('inactive')) {
      return _s('error_account_disabled');
    }
    if (msg.contains('buyer') || msg.contains('acheteur')) {
      return _s('error_buyer_only_login');
    }
    if (msg.contains('plafond')) {
      return _s('error_plafond_exceeded');
    }

    return null;
  }

  /// Remplace le wording legacy « matricule » par « login » dans les msgs API.
  static String _sanitizeLoginWording(String message) {
    return message
        .replaceAll(RegExp(r'\bMatricule\b'), 'Login')
        .replaceAll(RegExp(r'\bmatricule\b'), 'login')
        .replaceAll(RegExp(r'\bMATRICULE\b'), 'LOGIN');
  }
}
