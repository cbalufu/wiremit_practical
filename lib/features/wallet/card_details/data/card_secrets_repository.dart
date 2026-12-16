import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/fake_api/fake_api.dart';
import '../../../../core/result/result.dart';
import '../domain/card_secrets.dart';

abstract interface class CardSecretsRepository {
  Future<Result<CardSecrets>> getSecrets();
}

class ApiCardSecretsRepository implements CardSecretsRepository {
  const ApiCardSecretsRepository(this._api);

  final FakeApi _api;

  @override
  Future<Result<CardSecrets>> getSecrets() async =>
      switch (await _api.getCardSecrets()) {
        Ok(:final value) => Ok(
          CardSecrets(
            number: value['number']! as String,
            expiry: value['expiry']! as String,
            cvv: value['cvv']! as String,
          ),
        ),
        Failed() => const Failed(),
      };
}

final cardSecretsRepositoryProvider = Provider<CardSecretsRepository>(
  (ref) => ApiCardSecretsRepository(ref.watch(fakeApiProvider)),
);
