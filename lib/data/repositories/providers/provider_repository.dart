import 'package:flutter/foundation.dart';

import '../../../utils/result.dart';
import '../../services/api/model/banner_models.dart';
import '../../services/api/model/provider_models.dart';

/// Contrato do repositório de fornecedor do usuário autenticado.
abstract class ProviderRepository extends ChangeNotifier {
  ProviderModel? get currentProvider;

  Future<Result<List<CatalogServiceOption>>> loadCatalogServices();

  Future<Result<List<BannerModel>>> loadBanners({
    String? tenantId,
    String placement = 'explore_top',
  }) async => const Result.ok([]);

  Future<Result<ProviderSearchPage>> searchProviders(
    ProviderSearchQuery query,
  ) async => const Result.ok(
    ProviderSearchPage(items: [], currentPage: 1, lastPage: 1, total: 0),
  );

  Future<Result<ProviderModel>> fetchPublicProvider(String providerId) {
    return loadProvider(providerId);
  }

  /// Retorna o estado sincronizado mais recente de favorito para um fornecedor, se alterado na sessão.
  bool? favoriteOverrideFor(String providerId) => null;

  Future<Result<bool>> setProviderFavorite(
    String providerId, {
    required bool isFavorited,
  }) async => Result.ok(isFavorited);

  Future<Result<ProviderModel>> loadProvider(String providerId);

  Future<Result<ProviderModel>> createProvider(CreateProviderRequest request);

  Future<Result<ProviderModel>> updateProvider(
    String providerId,
    UpdateProviderRequest request,
  );

  Future<Result<ProviderServiceModel>> addProviderService(
    String providerId,
    CreateProviderServiceRequest request,
  );

  Future<Result<void>> removeProviderService(
    String providerId,
    String serviceId,
  );

  Future<Result<ProviderDocumentModel>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required ProviderDocumentFile file,
  });

  Future<Result<ProviderDocumentFile>> fetchProviderDocumentFile({
    required String providerId,
    required String documentId,
  });

  Future<Result<List<ProviderLocationModel>>> loadProviderLocations(
    String providerId,
  ) async => const Result.ok([]);

  Future<Result<ProviderLocationModel>> createProviderLocation(
    String providerId,
    SaveProviderLocationRequest request,
  ) async => const Result.error('Not implemented.');

  Future<Result<ProviderLocationModel>> updateProviderLocation(
    String providerId,
    String locationId,
    SaveProviderLocationRequest request,
  ) async => const Result.error('Not implemented.');

  Future<Result<void>> deleteProviderLocation(
    String providerId,
    String locationId,
  ) async => const Result.ok(null);

  Future<Result<List<ProviderMemberModel>>> loadProviderMembers(
    String providerId,
  ) async => const Result.ok([]);

  Future<Result<ProviderMemberModel>> updateProviderMember(
    String providerId,
    String memberId,
    UpdateProviderMemberRequest request,
  ) async => const Result.error('Not implemented.');

  Future<Result<ProviderMemberInvitationModel>> inviteProviderMember(
    String providerId,
    InviteProviderMemberRequest request,
  ) async => const Result.error('Not implemented.');

  Future<Result<List<ProviderMemberInvitationModel>>>
  loadProviderMemberInvitations(
    String providerId,
  ) async => const Result.ok([]);

  Future<Result<void>> revokeProviderMemberInvitation(
    String invitationToken,
  ) async => const Result.ok(null);

  void clear();
}
