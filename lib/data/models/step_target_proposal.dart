/// Status sebuah usulan target dari Stevi.
enum ProposalStatus {
  /// Menunggu keputusan pengguna. Target BELUM berubah.
  pending,

  /// Pengguna menekan "Terapkan"; target sudah disimpan.
  applied,

  /// Pengguna menekan "Tolak"; target tidak berubah.
  dismissed,
}

/// Usulan perubahan target langkah harian yang dibuat Gemini lewat function
/// calling (`propose_step_target`).
///
/// Usulan ini HANYA data. Target pengguna baru berubah setelah pengguna
/// mengonfirmasi lewat kartu di layar AI (lihat `ChatController`).
class StepTargetProposal {
  const StepTargetProposal({
    required this.currentTarget,
    required this.proposedTarget,
    required this.reason,
    required this.createdAt,
    this.status = ProposalStatus.pending,
  });

  /// Target saat usulan dibuat.
  final int currentTarget;

  /// Target yang diusulkan.
  final int proposedTarget;

  /// Alasan singkat dari Stevi (ditampilkan di kartu).
  final String reason;

  final DateTime createdAt;
  final ProposalStatus status;

  bool get isPending => status == ProposalStatus.pending;
  bool get isIncrease => proposedTarget > currentTarget;

  /// Selisih (positif = naik, negatif = turun).
  int get delta => proposedTarget - currentTarget;

  StepTargetProposal copyWith({ProposalStatus? status}) => StepTargetProposal(
    currentTarget: currentTarget,
    proposedTarget: proposedTarget,
    reason: reason,
    createdAt: createdAt,
    status: status ?? this.status,
  );
}
