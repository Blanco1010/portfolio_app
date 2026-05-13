import '../../domain/entities/fingerprint.dart';

/// Data Transfer Object (DTO) for Fingerprint.
/// Extends the domain entity with serialization logic (Factory pattern).
class FingerprintModel extends Fingerprint {
  const FingerprintModel({
    required super.id,
    required super.title,
    required super.fingerprintHash,
    required super.createdAt,
    required super.updatedAt,
  });

  factory FingerprintModel.fromJson(Map<String, dynamic> json) {
    return FingerprintModel(
      id: json['id'] as String,
      title: json['title'] as String,
      fingerprintHash: json['fingerprintHash'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'fingerprintHash': fingerprintHash,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory FingerprintModel.fromEntity(Fingerprint entity) {
    return FingerprintModel(
      id: entity.id,
      title: entity.title,
      fingerprintHash: entity.fingerprintHash,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
