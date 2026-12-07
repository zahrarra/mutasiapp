// lib/features/operator/presentation/providers/operator_verification_provider.dart
//
// Riverpod state management untuk fitur Verifikasi Operator.
// Sumber: ROLE-FLOW.md §4, SCREEN-SPEC.md OPR-001–004.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/result.dart';
import '../../../asset/domain/entities/asset.dart';
import '../../../asset/presentation/providers/asset_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../mutation/domain/entities/mutation.dart';
import '../../../mutation/domain/entities/mutation_status.dart';
import '../../../mutation/domain/usecases/get_pending_verifications_usecase.dart';
import '../../../mutation/domain/usecases/reject_mutation_operator_usecase.dart';
import '../../../mutation/domain/usecases/verify_mutation_usecase.dart';
import '../../../mutation/presentation/providers/mutation_provider.dart';

// ─── Use Case Providers ───────────────────────────────────────────────────────

final verifyMutationUseCaseProvider = Provider<VerifyMutationUseCase>((ref) {
  final repo = ref.watch(apiMutationRepositoryProvider);
  return VerifyMutationUseCase(repository: repo);
});

final getPendingVerificationsUseCaseProvider =
    Provider<GetPendingVerificationsUseCase>((ref) {
      final repo = ref.watch(apiMutationRepositoryProvider);
      return GetPendingVerificationsUseCase(repository: repo);
    });

final rejectMutationOperatorUseCaseProvider =
    Provider<RejectMutationOperatorUseCase>((ref) {
      final repo = ref.watch(apiMutationRepositoryProvider);
      return RejectMutationOperatorUseCase(repository: repo);
    });

/// Provider detail satu mutasi untuk Operator via API Laravel.
final operatorMutationDetailProvider = apiMutationDetailProvider;

/// Otomatis load asset dari AssetRepository berdasarkan assetId (SIMAK BMN).
final operatorMasterAssetProvider = FutureProvider.family<Asset?, String>((
  ref,
  assetId,
) async {
  final cleanId = assetId.trim();
  if (cleanId.isEmpty) return null;

  try {
    final apiRepo = ref.watch(apiAssetRepositoryProvider);
    final result = await apiRepo.getAssetById(cleanId);
    if (result is Success<Asset>) {
      return result.data;
    }
  } catch (_) {}

  try {
    final localRepo = ref.watch(assetRepositoryProvider);
    final localResult = await localRepo.getAssetById(cleanId);
    if (localResult is Success<Asset>) {
      return localResult.data;
    }
  } catch (_) {}

  return null;
});

// ─── Filter & Search State ───────────────────────────────────────────────────

enum MutationSortOrder {
  newest,
  oldest;

  String get displayName => switch (this) {
    MutationSortOrder.newest => 'Terbaru',
    MutationSortOrder.oldest => 'Terlama',
  };
}

enum OperatorStatusFilter {
  all,
  submitted,
  allocated,
  returned,
  completed,
  rejected;

  String get displayName => switch (this) {
    OperatorStatusFilter.all => 'Semua Status',
    OperatorStatusFilter.submitted => 'Menunggu Verifikasi',
    OperatorStatusFilter.allocated => 'Dialokasikan',
    OperatorStatusFilter.returned => 'Dikembalikan',
    OperatorStatusFilter.completed => 'Selesai',
    OperatorStatusFilter.rejected => 'Ditolak',
  };
}

enum OperatorCategoryFilter {
  all,
  ti,
  umum;

  String get displayName => switch (this) {
    OperatorCategoryFilter.all => 'Semua Kategori',
    OperatorCategoryFilter.ti => 'Aset TI',
    OperatorCategoryFilter.umum => 'Aset Umum',
  };
}

/// Helper untuk mendeteksi apakah aset termasuk kategori TI / IT.
bool isTiAsset(Mutation m) {
  final cat = m.asset.category.name.toLowerCase();
  final code = m.asset.category.code.toLowerCase();
  final name = m.asset.name.toLowerCase();
  final desc = (m.customAssetName ?? '').toLowerCase();
  return cat.contains('ti') ||
      cat.contains('it') ||
      code.contains('ti') ||
      code.contains('it') ||
      code.contains('elk') ||
      name.contains('laptop') ||
      name.contains('pc') ||
      name.contains('komputer') ||
      name.contains('printer') ||
      name.contains('server') ||
      name.contains('macbook') ||
      desc.contains('laptop') ||
      desc.contains('pc');
}

final operatorSearchQueryProvider = StateProvider<String>((ref) => '');

final operatorSortOrderProvider = StateProvider<MutationSortOrder>(
  (ref) => MutationSortOrder.newest,
);

final operatorStatusFilterProvider = StateProvider<OperatorStatusFilter>(
  (ref) => OperatorStatusFilter.submitted,
);

final operatorCategoryFilterProvider = StateProvider<OperatorCategoryFilter>(
  (ref) => OperatorCategoryFilter.all,
);

// ─── Mutations Data Providers ────────────────────────────────────────────────

/// Provider seluruh mutasi untuk Operator (in-memory mock / API).
final operatorAllMutationsProvider = FutureProvider<List<Mutation>>((
  ref,
) async {
  final useCase = ref.watch(getPendingVerificationsUseCaseProvider);
  final result = await useCase();

  if (result is Success<List<Mutation>>) {
    return result.data;
  } else if (result is AppFailure<List<Mutation>>) {
    throw Exception(result.failure.userMessage);
  }
  return [];
});

/// Statistik verifikasi untuk Dashboard Operator (OPR-001).
class VerificationStats {
  final int pendingCount;
  final int returnedCount;
  final int waitingAssetCount;
  final int tiCount;
  final int umumCount;

  const VerificationStats({
    required this.pendingCount,
    required this.returnedCount,
    required this.waitingAssetCount,
    this.tiCount = 0,
    this.umumCount = 0,
  });
}

final verificationStatsProvider = Provider<VerificationStats>((ref) {
  final asyncMutations = ref.watch(operatorAllMutationsProvider);

  return asyncMutations.when(
    data: (mutations) {
      final pending = mutations
          .where((m) => m.status == MutationStatus.submitted)
          .length;
      final returned = mutations
          .where((m) => m.status == MutationStatus.returned)
          .length;
      final waitingAsset = mutations
          .where((m) => m.status == MutationStatus.waitingAssetVerification)
          .length;
      final ti = mutations
          .where((m) => m.status == MutationStatus.submitted && isTiAsset(m))
          .length;
      final umum = mutations
          .where((m) => m.status == MutationStatus.submitted && !isTiAsset(m))
          .length;

      return VerificationStats(
        pendingCount: pending,
        returnedCount: returned,
        waitingAssetCount: waitingAsset,
        tiCount: ti,
        umumCount: umum,
      );
    },
    loading: () => const VerificationStats(
      pendingCount: 0,
      returnedCount: 0,
      waitingAssetCount: 0,
      tiCount: 0,
      umumCount: 0,
    ),
    error: (_, _) => const VerificationStats(
      pendingCount: 0,
      returnedCount: 0,
      waitingAssetCount: 0,
      tiCount: 0,
      umumCount: 0,
    ),
  );
});

/// Provider daftar pengajuan masuk yang difilter dan di-sort untuk Operator.
final filteredIncomingMutationsProvider = Provider<AsyncValue<List<Mutation>>>((
  ref,
) {
  final asyncAll = ref.watch(operatorAllMutationsProvider);
  final query = ref.watch(operatorSearchQueryProvider).toLowerCase().trim();
  final sortOrder = ref.watch(operatorSortOrderProvider);
  final statusFilter = ref.watch(operatorStatusFilterProvider);
  final categoryFilter = ref.watch(operatorCategoryFilterProvider);

  return asyncAll.whenData((mutations) {
    // 1. Filter status
    var list = mutations.where((m) {
      return switch (statusFilter) {
        OperatorStatusFilter.submitted =>
          m.status.historyCategory == MutationHistoryCategory.processing,
        OperatorStatusFilter.allocated =>
          m.status.historyCategory == MutationHistoryCategory.allocated,
        OperatorStatusFilter.returned =>
          m.status.historyCategory == MutationHistoryCategory.returned,
        OperatorStatusFilter.completed =>
          m.status.historyCategory == MutationHistoryCategory.completed,
        OperatorStatusFilter.rejected =>
          m.status.historyCategory == MutationHistoryCategory.rejected,
        OperatorStatusFilter.all => true,
      };
    }).toList();

    // 2. Filter kategori aset (TI vs Umum)
    if (categoryFilter != OperatorCategoryFilter.all) {
      list = list.where((m) {
        final isTi = isTiAsset(m);
        if (categoryFilter == OperatorCategoryFilter.ti) return isTi;
        if (categoryFilter == OperatorCategoryFilter.umum) return !isTi;
        return true;
      }).toList();
    }

    // 3. Search query filter (No. Tiket, Nama Aset, Pemohon, Lokasi)
    if (query.isNotEmpty) {
      list = list.where((m) {
        final matchTicket = m.ticketNumber.toLowerCase().contains(query);
        final matchAsset =
            m.asset.name.toLowerCase().contains(query) ||
            m.displayAssetName.toLowerCase().contains(query) ||
            m.asset.assetCode.toLowerCase().contains(query) ||
            m.displayAssetCode.toLowerCase().contains(query) ||
            m.displaySerialNumber.toLowerCase().contains(query) ||
            (m.customAssetName?.toLowerCase().contains(query) ?? false) ||
            (m.customSerialNumber?.toLowerCase().contains(query) ?? false);
        final matchApplicant = m.applicantName.toLowerCase().contains(query);
        final matchLocation = m.targetLocation.toLowerCase().contains(query);
        return matchTicket || matchAsset || matchApplicant || matchLocation;
      }).toList();
    }

    // 4. Sort order berdasarkan createdAt
    list.sort((a, b) {
      if (sortOrder == MutationSortOrder.newest) {
        return b.createdAt.compareTo(a.createdAt);
      } else {
        return a.createdAt.compareTo(b.createdAt);
      }
    });

    return list;
  });
});

// ─── Verification Action Notifier ────────────────────────────────────────────

class VerificationActionState {
  final bool isLoading;
  final String? error;
  final String? successMessage;
  final Mutation? result;

  const VerificationActionState({
    this.isLoading = false,
    this.error,
    this.successMessage,
    this.result,
  });

  VerificationActionState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
    Mutation? result,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return VerificationActionState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
      result: result ?? this.result,
    );
  }
}

class VerificationActionNotifier
    extends StateNotifier<VerificationActionState> {
  final VerifyMutationUseCase verifyUseCase;
  final RejectMutationOperatorUseCase rejectUseCase;
  final Ref ref;

  VerificationActionNotifier({
    required this.verifyUseCase,
    required this.rejectUseCase,
    required this.ref,
  }) : super(const VerificationActionState());

  /// Eksekusi Verifikasi Valid
  Future<bool> verify({
    required String mutationId,
    bool requiresKadivApproval = false,
    String? notes,
  }) async {
    final authState = ref.read(authStateProvider);
    final operatorName = authState.user?.name ?? 'Operator';

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );

    final result = await verifyUseCase(
      mutationId: mutationId,
      operatorName: operatorName,
      requiresKadivApproval: requiresKadivApproval,
      notes: notes,
    );

    if (result is Success<Mutation>) {
      state = VerificationActionState(
        isLoading: false,
        successMessage: 'Pengajuan mutasi berhasil diverifikasi dan diteruskan ke Bagian Aset.',
        result: result.data,
      );
      // Invalidate list agar ter-refresh

      invalidateAllRoleMutationProviders(ref, mutationId);
      return true;
    } else if (result is AppFailure<Mutation>) {
      state = VerificationActionState(
        isLoading: false,
        error: result.failure.userMessage,
      );
      return false;
    }

    state = const VerificationActionState(
      isLoading: false,
      error: 'Terjadi kesalahan sistem saat memverifikasi.',
    );
    return false;
  }

  /// Eksekusi Penolakan Pengajuan oleh Operator (data tidak lengkap).
  ///
  /// Revisi alur Portum: Operator kini berwenang menolak pengajuan yang
  /// datanya tidak lengkap (POST /mutations/{id}/reject-by-operator).
  Future<bool> reject({
    required String mutationId,
    required String reason,
  }) async {
    final authState = ref.read(authStateProvider);
    final operatorName = authState.user?.name ?? 'Operator';

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );

    final result = await rejectUseCase(
      mutationId: mutationId,
      reason: reason,
      operatorName: operatorName,
    );

    if (result is Success<Mutation>) {
      state = VerificationActionState(
        isLoading: false,
        successMessage:
            'Pengajuan mutasi ditolak karena data tidak lengkap.',
        result: result.data,
      );
      // Invalidate HANYA daftar (list), bukan detail.
      // Layar detail masih tampil dan langsung di-pop setelah tolak berhasil.
      // Kalau provider detail ikut di-invalidate di sini, layar detail akan
      // rebuild sesaat (loading -> refetch data berstatus ditolak) sebelum
      // sempat tertutup — itulah yang memunculkan kilatan layar merah.
      // Provider detail di-invalidate ulang saat detail dibuka kembali
      // (lihat operator_mutations_screen.dart), jadi data tetap segar.
      invalidateAllRoleMutationProviders(ref, mutationId, false);
      return true;
    } else if (result is AppFailure<Mutation>) {
      state = VerificationActionState(
        isLoading: false,
        error: result.failure.userMessage,
      );
      return false;
    }

    state = const VerificationActionState(
      isLoading: false,
      error: 'Terjadi kesalahan sistem saat menolak pengajuan.',
    );
    return false;
  }

  void reset() {
    state = const VerificationActionState();
  }
}

final verificationActionProvider =
    StateNotifierProvider<VerificationActionNotifier, VerificationActionState>((
      ref,
    ) {
      final verifyUseCase = ref.watch(verifyMutationUseCaseProvider);
      final rejectUseCase = ref.watch(rejectMutationOperatorUseCaseProvider);
      return VerificationActionNotifier(
        verifyUseCase: verifyUseCase,
        rejectUseCase: rejectUseCase,
        ref: ref,
      );
    });
