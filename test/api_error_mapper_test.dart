import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';

void main() {
  test('maps 401 invalid credentials to french message', () {
    final error = DioException(
      requestOptions: RequestOptions(path: '/auth/login'),
      response: Response(
        requestOptions: RequestOptions(path: '/auth/login'),
        statusCode: 401,
        data: {
          'error': {'message': 'Invalid matricule or password'},
        },
      ),
      type: DioExceptionType.badResponse,
    );

    expect(
      ApiErrorMapper.fromException(error),
      'Matricule ou mot de passe incorrect.',
    );
  });

  test('maps 422 email .test validation to clear message', () {
    final error = DioException(
      requestOptions: RequestOptions(path: '/auth/login'),
      response: Response(
        requestOptions: RequestOptions(path: '/auth/login'),
        statusCode: 422,
        data: {
          'detail': 'Validation error',
          'fields': [
            {
              'field': 'email',
              'message':
                  'value is not a valid email address: The part after the @-sign is a special-use or reserved name',
            },
          ],
        },
      ),
      type: DioExceptionType.badResponse,
    );

    expect(
      ApiErrorMapper.fromException(error),
      contains('.test'),
    );
  });

  test('maps disabled account message', () {
    final error = DioException(
      requestOptions: RequestOptions(path: '/auth/login'),
      response: Response(
        requestOptions: RequestOptions(path: '/auth/login'),
        statusCode: 401,
        data: {
          'error': {'message': 'Account is disabled'},
        },
      ),
      type: DioExceptionType.badResponse,
    );

    expect(
      ApiErrorMapper.fromException(error),
      'Compte desactive. Contactez l administrateur.',
    );
  });
}
