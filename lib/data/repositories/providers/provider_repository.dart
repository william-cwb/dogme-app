import 'package:flutter/foundation.dart';

import '../../../utils/result.dart';
import '../../services/api/model/provider_models.dart';

/// Contrato do repositório de fornecedor do usuário autenticado.
abstract class ProviderRepository extends ChangeNotifier {
  ProviderModel? get currentProvider;

  Future<Result<List<CatalogServiceOption>>> loadCatalogServices();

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

  void clear();
}
