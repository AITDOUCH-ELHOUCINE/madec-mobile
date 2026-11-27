import 'package:dio/dio.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';

class PaymentRemoteDataSource {
  const PaymentRemoteDataSource(this._dio);
  final Dio _dio;

  /// Codes API officiels de GET /payment-methods.
  static const validModes = {
    'especes',
    'carte',
    'deduction_salaire',
  };

  /// Fee rate applied to espèces orders, as a fraction (0.25 = 25%).
  /// Admin-editable server-side; falls back to [AppConfig.fixedTaxRate] on any
  /// error or invalid value so checkout is never blocked.
  Future<double> getCashFeeRate() async {
    try {
      final response = await _dio.get(ApiEndpoints.settingsCashFeeRate);
      final data = response.data;
      if (data is Map && data['rate'] is num) {
        final rate = (data['rate'] as num).toDouble();
        if (rate >= 0 && rate <= 1) {
          return rate;
        }
      }
    } catch (_) {
      // ignore — use the fallback below
    }
    return AppConfig.fixedTaxRate;
  }

  /// Allowed payment modes for the current user (source of truth for UI).
  /// Do not use raw `user.payment_mode` (may be `les_deux`, CSV, etc.).
  Future<List<String>> getMyPaymentMethods() async {
    final response = await _dio.get(ApiEndpoints.paymentMethods);
    final modes = _parseModes(response.data);

    if (modes.isNotEmpty) {
      return modes;
    }

    return const ['especes'];
  }

  static List<String> _parseModes(dynamic data) {
    Iterable<dynamic> raw;
    if (data is List) {
      raw = data;
    } else if (data is Map) {
      final nested = data['payment_methods'] ??
          data['methods'] ??
          data['modes'] ??
          data['items'];
      if (nested is! List) return const [];
      raw = nested;
    } else {
      return const [];
    }

    final seen = <String>{};
    final modes = <String>[];
    for (final e in raw) {
      final mode = _normalizeMode(e);
      if (mode == null || !seen.add(mode)) continue;
      modes.add(mode);
    }
    return modes;
  }

  static String? _normalizeMode(dynamic raw) {
    if (raw is Map) {
      final code = raw['code'] ?? raw['mode'] ?? raw['payment_mode'] ?? raw['id'];
      return _normalizeMode(code);
    }
    final value = raw?.toString().trim().toLowerCase() ?? '';
    if (value.isEmpty) return null;
    // Legacy aliases → API codes.
    if (value == 'salaire' || value == 'salary') return 'deduction_salaire';
    if (value == 'cash') return 'especes';
    if (value == 'card') return 'carte';
    if (validModes.contains(value)) return value;
    return null;
  }
}
