import 'package:my_madec/core/error/app_exception.dart';

class ApiException extends AppException {
  const ApiException(super.message, {this.statusCode});
  final int? statusCode;
}

