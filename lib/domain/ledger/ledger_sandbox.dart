/// Simulation locale de comptabilité pour tests uniquement.
/// Ce fichier ne se connecte ni à Firebase ni à un serveur et ne crédite aucun vrai compte.
library;

import 'dart:async';

const int bytesPerGo = 1024 * 1024 * 1024;

enum SandboxStatus { active, blocked, expired }
enum SandboxCodeStatus { available, used, cancelled }

class SandboxReseller {
  SandboxReseller({required this.id, required this.availableBytes, this.status = SandboxStatus.active})
      : frozenBytes = 0, distributedBytes = 0;
  final String id;
  int availableBytes, frozenBytes, distributedBytes;
  SandboxStatus status;
}

class SandboxClient {
  SandboxClient({required this.id, required this.expiresAt, this.status = SandboxStatus.active})
      : totalBytes = 0, remainingBytes = 0, consumedBytes = 0;
  final String id;
  final DateTime expiresAt;
  SandboxStatus status;
  int totalBytes, remainingBytes, consumedBytes;
  bool get canConnect => status == SandboxStatus.active &&
      DateTime.now().isBefore(expiresAt) && remainingBytes > 0;
}

class SandboxRecharge {
  SandboxRecharge({required this.id, required this.resellerId, required this.clientId,
    required this.amountBytes, required this.createdAt})
      : consumedBytes = 0, cancelled = false;
  final String id, resellerId, clientId;
  final int amountBytes;
  final DateTime createdAt;
  int consumedBytes;
  bool cancelled;
}

class SandboxCode {
  SandboxCode({required this.id, required this.resellerId, required this.amountBytes,
    required this.createdAt})
      : status = SandboxCodeStatus.available;
  final String id, resellerId;
  final int amountBytes;
  final DateTime createdAt;
  SandboxCodeStatus status;
}

class SandboxResult {
  const SandboxResult(this.success, this.message, {this.duplicate = false, this.amountBytes = 0});
  final bool success, duplicate;
  final String message;
  final int amountBytes;
}

class LedgerSandbox {
  LedgerSandbox({required this.reseller, required this.now})
      : _tail = Future<void>.value();
  final SandboxReseller reseller;
  final DateTime Function() now;
  final Map<String, SandboxClient> clients = {};
  final Map<String, SandboxRecharge> recharges = {};
  final Map<String, SandboxCode> codes = {};
  final Map<String, SandboxResult> _requests = {};
  Future<void> _tail;

  // Sérialise les opérations pour empêcher deux mouvements simultanés dans la simulation.
  Future<T> _serial<T>(FutureOr<T> Function() operation) async {
    final previous = _tail;
    final gate = Completer<void>();
    _tail = gate.future;
    await previous;
    try {
      return await operation();
    } finally {
      gate.complete();
    }
  }

  Future<SandboxResult> rechargeClient({
    required String requestId, required String clientId, required int amountBytes,
  }) => _serial(() {
    final old = _requests[requestId];
    if (old != null) return SandboxResult(old.success, old.message, duplicate: true, amountBytes: old.amountBytes);
    final client = clients[clientId];
    late SandboxResult result;
    if (reseller.status != SandboxStatus.active) {
      result = const SandboxResult(false, 'Revendeur bloqué.');
    } else if (client == null) {
      result = const SandboxResult(false, 'Client introuvable.');
    } else if (amountBytes <= 0) {
      result = const SandboxResult(false, 'Montant invalide.');
    } else if (reseller.availableBytes < amountBytes) {
      result = const SandboxResult(false, 'Stock insuffisant.');
    } else {
      final before = reseller.availableBytes;
      reseller.availableBytes -= amountBytes;
      reseller.distributedBytes += amountBytes;
      client.totalBytes += amountBytes;
      client.remainingBytes += amountBytes;
      recharges[requestId] = SandboxRecharge(id: requestId, resellerId: reseller.id,
        clientId: clientId, amountBytes: amountBytes, createdAt: now());
      result = SandboxResult(true, 'Recharge acceptée.', amountBytes: amountBytes);
      assert(before - reseller.availableBytes == amountBytes);
    }
    _requests[requestId] = result;
    return result;
  });

  Future<SandboxResult> createCode({required String codeId, required int amountBytes}) => _serial(() {
    if (codes.containsKey(codeId)) return const SandboxResult(false, 'Code déjà existant.');
    if (reseller.status != SandboxStatus.active) return const SandboxResult(false, 'Revendeur bloqué.');
    if (amountBytes <= 0 || reseller.availableBytes < amountBytes) {
      return const SandboxResult(false, 'Stock insuffisant.');
    }
    reseller.availableBytes -= amountBytes;
    reseller.frozenBytes += amountBytes;
    codes[codeId] = SandboxCode(id: codeId, resellerId: reseller.id,
      amountBytes: amountBytes, createdAt: now());
    return SandboxResult(true, 'Code créé et stock gelé.', amountBytes: amountBytes);
  });

  Future<SandboxResult> cancelCode({required String codeId}) => _serial(() {
    final code = codes[codeId];
    if (code == null || code.status != SandboxCodeStatus.available) {
      return const SandboxResult(false, 'Code introuvable, utilisé ou déjà annulé.');
    }
    if (now().isAfter(code.createdAt.add(const Duration(hours: 24)))) {
      return const SandboxResult(false, 'Délai de 24 heures dépassé.');
    }
    code.status = SandboxCodeStatus.cancelled;
    reseller.frozenBytes -= code.amountBytes;
    reseller.availableBytes += code.amountBytes;
    return SandboxResult(true, 'Code annulé, stock restitué.', amountBytes: code.amountBytes);
  });

  Future<SandboxResult> useCode({required String codeId, required String clientId}) => _serial(() {
    final code = codes[codeId];
    final client = clients[clientId];
    if (code == null || client == null) return const SandboxResult(false, 'Code ou client introuvable.');
    if (code.status != SandboxCodeStatus.available) return const SandboxResult(false, 'Code déjà utilisé ou annulé.');
    if (reseller.status != SandboxStatus.active) return const SandboxResult(false, 'Revendeur bloqué.');
    code.status = SandboxCodeStatus.used;
    reseller.frozenBytes -= code.amountBytes;
    reseller.distributedBytes += code.amountBytes;
    client.totalBytes += code.amountBytes;
    client.remainingBytes += code.amountBytes;
    recharges[codeId] = SandboxRecharge(id: codeId, resellerId: reseller.id,
      clientId: clientId, amountBytes: code.amountBytes, createdAt: now());
    return SandboxResult(true, 'Code utilisé.', amountBytes: code.amountBytes);
  });

  Future<SandboxResult> recordConsumption({required String rechargeId, required int amountBytes}) => _serial(() {
    final recharge = recharges[rechargeId];
    final client = recharge == null ? null : clients[recharge.clientId];
    if (recharge == null || client == null || recharge.cancelled) {
      return const SandboxResult(false, 'Recharge introuvable ou annulée.');
    }
    if (amountBytes <= 0 || amountBytes > client.remainingBytes ||
        recharge.consumedBytes + amountBytes > recharge.amountBytes) {
      return const SandboxResult(false, 'Consommation invalide.');
    }
    client.remainingBytes -= amountBytes;
    client.consumedBytes += amountBytes;
    recharge.consumedBytes += amountBytes;
    return SandboxResult(true, 'Consommation enregistrée.', amountBytes: amountBytes);
  });

  Future<SandboxResult> cancelRecharge({required String rechargeId}) => _serial(() {
    final recharge = recharges[rechargeId];
    if (recharge == null || recharge.cancelled) return const SandboxResult(false, 'Recharge introuvable ou déjà annulée.');
    if (now().isAfter(recharge.createdAt.add(const Duration(hours: 24)))) {
      return const SandboxResult(false, 'Délai de 24 heures dépassé.');
    }
    final client = clients[recharge.clientId]!;
    final returned = recharge.amountBytes - recharge.consumedBytes;
    if (returned < 0 || client.remainingBytes < returned) {
      return const SandboxResult(false, 'Solde incohérent : annulation refusée.');
    }
    client.remainingBytes -= returned;
    client.totalBytes -= returned;
    reseller.distributedBytes -= returned;
    reseller.availableBytes += returned;
    recharge.cancelled = true;
    return SandboxResult(true, 'Annulation acceptée : seule la partie non consommée revient.',
      amountBytes: returned);
  });

  SandboxResult connectionDecision(String clientId) {
    final client = clients[clientId];
    if (client == null) return const SandboxResult(false, 'Client introuvable.');
    if (client.status == SandboxStatus.blocked) return const SandboxResult(false, 'Client bloqué.');
    if (client.status == SandboxStatus.expired || !now().isBefore(client.expiresAt)) {
      return const SandboxResult(false, 'Compte expiré.');
    }
    if (client.remainingBytes <= 0) return const SandboxResult(false, 'Solde à zéro.');
    return const SandboxResult(true, 'Accès autorisé.');
  }
}
