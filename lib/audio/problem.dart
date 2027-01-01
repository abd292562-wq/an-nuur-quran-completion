/// Waxyaabaha codka u diidi kara. Midkoodna aamusnaan laguma dhaafo (§12).
enum ProblemKind {
  /// Aayaddu app-ka kuma jirto.
  missing,

  /// Kaydka taleefanku wuu buuxaa.
  storageFull,

  /// Player-ku faylka wuu furi waayay.
  unplayable,
}

class AudioProblem implements Exception {
  const AudioProblem(this.kind, {this.ayah});

  final ProblemKind kind;
  final int? ayah;

  @override
  bool operator ==(Object other) => other is AudioProblem && other.kind == kind && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(kind, ayah);

  @override
  String toString() => 'AudioProblem(${kind.name}, aayad: $ayah)';
}
