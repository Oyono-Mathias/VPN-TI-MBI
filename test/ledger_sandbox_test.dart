import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_ti_mbi/domain/ledger/ledger_sandbox.dart';

void main() {
  late DateTime clock;
  late LedgerSandbox ledger;
  late SandboxClient client;

  setUp(() {
    clock = DateTime.utc(2026, 12, 26, 12);
    ledger = LedgerSandbox(
      reseller: SandboxReseller(id: 'rev-1', availableBytes: 20 * bytesPerGo),
      now: () => clock,
    );
    client = SandboxClient(id: 'user-1', expiresAt: clock.add(const Duration(days: 30)));
    ledger.clients[client.id] = client;
  });

  test('recharge : stock et solde avant/après sont exacts', () async {
    expect(ledger.reseller.availableBytes, 20 * bytesPerGo);
    expect(client.remainingBytes, 0);
    final result = await ledger.rechargeClient(
      requestId: 'r-1', clientId: client.id, amountBytes: 5 * bytesPerGo);
    expect(result.success, isTrue);
    expect(ledger.reseller.availableBytes, 15 * bytesPerGo);
    expect(ledger.reseller.distributedBytes, 5 * bytesPerGo);
    expect(client.totalBytes, 5 * bytesPerGo);
    expect(client.remainingBytes, 5 * bytesPerGo);
  });

  test('un code de recharge est utilisable une seule fois', () async {
    final created = await ledger.createCode(codeId: 'CODE-1', amountBytes: 5 * bytesPerGo);
    expect(created.success, isTrue);
    expect(ledger.reseller.frozenBytes, 5 * bytesPerGo);
    final first = await ledger.useCode(codeId: 'CODE-1', clientId: client.id);
    final second = await ledger.useCode(codeId: 'CODE-1', clientId: client.id);
    expect(first.success, isTrue);
    expect(second.success, isFalse);
    expect(client.remainingBytes, 5 * bytesPerGo);
    expect(ledger.reseller.distributedBytes, 5 * bytesPerGo);
    expect(ledger.reseller.frozenBytes, 0);
  });

  test('recharge refusée si le stock est insuffisant', () async {
    ledger.reseller.availableBytes = 4 * bytesPerGo;
    final result = await ledger.rechargeClient(
      requestId: 'r-2', clientId: client.id, amountBytes: 5 * bytesPerGo);
    expect(result.success, isFalse);
    expect(ledger.reseller.availableBytes, 4 * bytesPerGo);
    expect(client.remainingBytes, 0);
  });

  test('annulation sous 24 h restitue uniquement la partie non consommée', () async {
    await ledger.rechargeClient(requestId: 'r-3', clientId: client.id, amountBytes: 5 * bytesPerGo);
    await ledger.recordConsumption(rechargeId: 'r-3', amountBytes: 2 * bytesPerGo);
    final result = await ledger.cancelRecharge(rechargeId: 'r-3');
    expect(result.success, isTrue);
    expect(result.amountBytes, 3 * bytesPerGo);
    expect(client.remainingBytes, 0);
    expect(client.totalBytes, 2 * bytesPerGo);
    expect(ledger.reseller.availableBytes, 18 * bytesPerGo);
    expect(ledger.reseller.distributedBytes, 2 * bytesPerGo);
  });

  test('annulation refusée après 24 h', () async {
    await ledger.rechargeClient(requestId: 'r-4', clientId: client.id, amountBytes: 5 * bytesPerGo);
    clock = clock.add(const Duration(hours: 24, seconds: 1));
    final result = await ledger.cancelRecharge(rechargeId: 'r-4');
    expect(result.success, isFalse);
    expect(client.remainingBytes, 5 * bytesPerGo);
    expect(ledger.reseller.availableBytes, 15 * bytesPerGo);
  });

  test('client avec 0 Go est refusé', () {
    expect(ledger.connectionDecision(client.id).success, isFalse);
  });

  test('client expiré est refusé', () {
    clock = clock.add(const Duration(days: 31));
    expect(ledger.connectionDecision(client.id).success, isFalse);
  });

  test('client bloqué est refusé', () {
    client.status = SandboxStatus.blocked;
    expect(ledger.connectionDecision(client.id).success, isFalse);
  });

  test('revendeur bloqué ne peut pas recharger', () async {
    ledger.reseller.status = SandboxStatus.blocked;
    final result = await ledger.rechargeClient(
      requestId: 'r-5', clientId: client.id, amountBytes: bytesPerGo);
    expect(result.success, isFalse);
    expect(ledger.reseller.availableBytes, 20 * bytesPerGo);
    expect(client.remainingBytes, 0);
  });

  test('deux demandes identiques simultanées ne débitent qu’une fois', () async {
    final results = await Future.wait([
      ledger.rechargeClient(requestId: 'same-request', clientId: client.id, amountBytes: 5 * bytesPerGo),
      ledger.rechargeClient(requestId: 'same-request', clientId: client.id, amountBytes: 5 * bytesPerGo),
    ]);
    expect(results.where((r) => r.success).length, 2);
    expect(results.where((r) => r.duplicate).length, 1);
    expect(ledger.reseller.availableBytes, 15 * bytesPerGo);
    expect(client.remainingBytes, 5 * bytesPerGo);
  });

  test('deux recharges concurrentes différentes ne dépassent jamais le stock', () async {
    ledger.reseller.availableBytes = 5 * bytesPerGo;
    final results = await Future.wait([
      ledger.rechargeClient(requestId: 'parallel-a', clientId: client.id, amountBytes: 5 * bytesPerGo),
      ledger.rechargeClient(requestId: 'parallel-b', clientId: client.id, amountBytes: 5 * bytesPerGo),
    ]);
    expect(results.where((r) => r.success && !r.duplicate).length, 1);
    expect(results.where((r) => !r.success).length, 1);
    expect(ledger.reseller.availableBytes, 0);
    expect(client.remainingBytes, 5 * bytesPerGo);
  });

  test('un code annulé ne peut pas être utilisé', () async {
    await ledger.createCode(codeId: 'CODE-2', amountBytes: bytesPerGo);
    // Une annulation de code non utilisé rend son montant au stock.
    ledger.codes['CODE-2']!.status = SandboxCodeStatus.cancelled;
    ledger.reseller.frozenBytes -= bytesPerGo;
    ledger.reseller.availableBytes += bytesPerGo;
    final result = await ledger.useCode(codeId: 'CODE-2', clientId: client.id);
    expect(result.success, isFalse);
    expect(client.remainingBytes, 0);
  });

  test('les montants non positifs sont refusés sans modifier les soldes', () async {
    final result = await ledger.rechargeClient(
      requestId: 'r-zero', clientId: client.id, amountBytes: 0);
    expect(result.success, isFalse);
    expect(ledger.reseller.availableBytes, 20 * bytesPerGo);
    expect(client.remainingBytes, 0);
  });
}
