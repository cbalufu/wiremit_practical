import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/fake_api/fake_api.dart';
import '../../../../core/result/result.dart';
import '../domain/add_card_answer.dart';

abstract interface class WalletRepository {
  Future<Result<AddCardAnswer>> addCard({required String code});
}

class ApiWalletRepository implements WalletRepository {
  const ApiWalletRepository(this._api);

  final FakeApi _api;

  @override
  Future<Result<AddCardAnswer>> addCard({required String code}) async =>
      switch (await _api.addCardToWallet(code: code)) {
        Ok(:final value) => switch (value['status']) {
          'added' => const Ok(AddCardAnswer.added),
          'wrong_code' => const Ok(AddCardAnswer.wrongCode),
          'not_eligible' => const Ok(AddCardAnswer.notEligible),
          // An answer this app doesn't know mustn't count as a wrong code.
          _ => const Failed(),
        },
        Failed() => const Failed(),
      };
}

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => ApiWalletRepository(ref.watch(fakeApiProvider)),
);
