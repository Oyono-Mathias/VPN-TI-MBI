/// Modèles de données préparés pour Firestore.
/// Les montants sont toujours des nombres entiers d'octets (pas des Go décimaux).
enum AccountStatus { pending, active, blocked, suspended }
enum CodeStatus { available, used, cancelled, expired }
enum RechargeStatus { active, cancelled, expired }

class ClientAccount {
  const ClientAccount({required this.uid, required this.hwid, required this.resellerUid,
    required this.totalBytes, required this.remainingBytes, required this.consumedBytes,
    required this.expiresAt, required this.status, required this.createdAt, required this.updatedAt});
  final String uid, hwid, resellerUid;
  final int totalBytes, remainingBytes, consumedBytes;
  final DateTime? expiresAt;
  final AccountStatus status;
  final DateTime createdAt, updatedAt;
  Map<String, Object?> toFirestore() => {
    'hwid': hwid, 'resellerUid': resellerUid, 'totalBytes': totalBytes,
    'remainingBytes': remainingBytes, 'consumedBytes': consumedBytes,
    'expiresAt': expiresAt, 'status': status.name, 'createdAt': createdAt, 'updatedAt': updatedAt,
  };
}

class ResellerAccount {
  const ResellerAccount({required this.uid, required this.name, required this.status,
    required this.availableBytes, required this.allocatedBytes, required this.frozenBytes,
    required this.distributedBytes, required this.createdAt, required this.updatedAt});
  final String uid, name;
  final AccountStatus status;
  final int availableBytes, allocatedBytes, frozenBytes, distributedBytes;
  final DateTime createdAt, updatedAt;
  Map<String, Object?> toFirestore() => {
    'name': name, 'status': status.name, 'availableBytes': availableBytes,
    'allocatedBytes': allocatedBytes, 'frozenBytes': frozenBytes,
    'distributedBytes': distributedBytes, 'createdAt': createdAt, 'updatedAt': updatedAt,
  };
}

class AdminAccount {
  const AdminAccount({required this.uid, required this.email, required this.active, required this.createdAt});
  final String uid, email;
  final bool active;
  final DateTime createdAt;
  Map<String, Object?> toFirestore() => {'email': email, 'active': active, 'createdAt': createdAt};
}

class RechargeCode {
  const RechargeCode({required this.id, required this.resellerUid, required this.amountBytes,
    required this.durationDays, required this.status, required this.createdAt,
    required this.expiresAt, this.usedByUid, this.usedAt});
  final String id, resellerUid;
  final int amountBytes, durationDays;
  final CodeStatus status;
  final DateTime createdAt, expiresAt;
  final String? usedByUid;
  final DateTime? usedAt;
  Map<String, Object?> toFirestore() => {
    'resellerUid': resellerUid, 'amountBytes': amountBytes, 'durationDays': durationDays,
    'status': status.name, 'createdAt': createdAt, 'expiresAt': expiresAt,
    'usedByUid': usedByUid, 'usedAt': usedAt,
  };
}

class RechargeRecord {
  const RechargeRecord({required this.id, required this.resellerUid, required this.clientUid,
    required this.amountBytes, required this.consumedBytes, required this.status,
    required this.createdAt, required this.modifiableUntil});
  final String id, resellerUid, clientUid;
  final int amountBytes, consumedBytes;
  final RechargeStatus status;
  final DateTime createdAt, modifiableUntil;
  Map<String, Object?> toFirestore() => {
    'resellerUid': resellerUid, 'clientUid': clientUid, 'amountBytes': amountBytes,
    'consumedBytes': consumedBytes, 'status': status.name, 'createdAt': createdAt,
    'modifiableUntil': modifiableUntil,
  };
}

class AuditEvent {
  const AuditEvent({required this.id, required this.actorUid, required this.action,
    required this.targetUid, required this.amountBytes, required this.before,
    required this.after, required this.createdAt});
  final String id, actorUid, action, targetUid;
  final int amountBytes;
  final Map<String, Object?> before, after;
  final DateTime createdAt;
  Map<String, Object?> toFirestore() => {
    'actorUid': actorUid, 'action': action, 'targetUid': targetUid,
    'amountBytes': amountBytes, 'before': before, 'after': after, 'createdAt': createdAt,
  };
}

class VpnServer {
  const VpnServer({required this.id, required this.name, required this.country,
    required this.address, required this.status, required this.loadPercent,
    required this.visible, required this.createdAt, required this.updatedAt});
  final String id, name, country, address, status;
  final int loadPercent;
  final bool visible;
  final DateTime createdAt, updatedAt;
  Map<String, Object?> toFirestore() => {
    'name': name, 'country': country, 'address': address, 'status': status,
    'loadPercent': loadPercent, 'visible': visible, 'createdAt': createdAt, 'updatedAt': updatedAt,
  };
}
