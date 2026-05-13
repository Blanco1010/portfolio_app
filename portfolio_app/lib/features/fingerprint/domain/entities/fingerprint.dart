/// Domain entity representing a registered fingerprint.
/// Immutable — business logic does not depend on serialization details.
class Fingerprint {
  final String id;
  final String title;
  final String fingerprintHash;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Fingerprint({
    required this.id,
    required this.title,
    required this.fingerprintHash,
    required this.createdAt,
    required this.updatedAt,
  });

  Fingerprint copyWith({
    String? id,
    String? title,
    String? fingerprintHash,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Fingerprint(
      id: id ?? this.id,
      title: title ?? this.title,
      fingerprintHash: fingerprintHash ?? this.fingerprintHash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
