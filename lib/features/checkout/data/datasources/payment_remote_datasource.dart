import 'package:dio/dio.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';

class PaymentRemoteDataSource {
  const PaymentRemoteDataSource(this._dio);
  final Dio _dio;

  static const _validModes = {'especes', 'carte'};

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
