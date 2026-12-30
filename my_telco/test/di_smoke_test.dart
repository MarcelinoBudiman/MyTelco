import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_telco/core/di/injection.dart';

void main() {

  setUp(() async {
    await getIt.reset();
    configureDependencies();
  });

  test('resolves all named Dio singletons as distinct instances', () {

    final bootstrap = getIt.get<Dio>(instanceName: 'bootstrapDio');
    final refresh = getIt.get<Dio>(instanceName: 'refreshDio');
    final uciam = getIt.get<Dio>(instanceName: 'uciamDio');

    expect(identical(bootstrap, refresh), isFalse);
    expect(identical(bootstrap, uciam), isFalse);
    expect(identical(refresh, uciam), isFalse);

  });

}