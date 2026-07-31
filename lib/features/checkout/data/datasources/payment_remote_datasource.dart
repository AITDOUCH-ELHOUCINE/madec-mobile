import 'package:dio/dio.dart';
import 'package:my_madec/core/config/app_config.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';

class PaymentRemoteDataSource {
  const PaymentRemoteDataSource(this._dio);
  final Dio _dio;

  static const _validModes = {'especes', 'carte'};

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

  Future<List<String>> getMyPaymentMethods() async {
    final response = await _dio.get(ApiEndpoints.paymentMethods);
    final data = response.data;

    if (data is! List) {
      return const ['especes'];
    }

    final modes = data
        .map((e) => e.toString().trim())
        .where((mode) => _validModes.contains(mode))
        .toList();

    if (modes.isNotEmpty) {
      return modes;
    }

    return const ['especes'];
  }
}
