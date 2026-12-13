import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/clock/clock.dart';
import '../../../../core/fake_api/fake_api.dart';
import '../../../../core/result/result.dart';
import '../domain/account.dart';
import 'account_dto.dart';

abstract interface class AccountRepository {
  Future<Result<Account>> getAccount();
}

class ApiAccountRepository implements AccountRepository {
  const ApiAccountRepository(this._api, this._now);

  final FakeApi _api;
  final DateTime Function() _now;

  @override
  Future<Result<Account>> getAccount() async =>
      switch (await _api.getDashboard()) {
        Ok(:final value) => Ok(
          AccountDto.fromJson(value).toDomain(updatedAt: _now()),
        ),
        Failed() => const Failed(),
      };
}

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => ApiAccountRepository(
    ref.watch(fakeApiProvider),
    ref.watch(clockProvider),
  ),
);
