
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:my_telco/core/config/env.dart';

@module
abstract class DioModule {
  @Named('bootstrapDio')
  @lazySingleton
  Dio get bootstrapDio => _createBaseDio();

  @Named('refreshDio')
  @lazySingleton
  Dio get refreshDio => _createBaseDio();

  @Named('uciamDio')
  @lazySingleton
  Dio get uciamDio => _createBaseDio();

  Dio _createBaseDio() {

    return Dio(BaseOptions(
      baseUrl: Env.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 10),
      headers: const {'Content-Type': 'application/json'},
    ));
  }

}