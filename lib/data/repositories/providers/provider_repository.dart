import 'package:flutter/foundation.dart';

import '../../../utils/result.dart';
import '../../services/api/model/provider_models.dart';

/// Contrato do repositório de fornecedor do usuário autenticado.
abstract class ProviderRepository extends ChangeNotifier {
  ProviderModel? get currentProvider;

  Future<Result<List<CatalogServiceOption>>> loadCatalogServices();

  Future<Result<ProviderModel>> createProvider(CreateProviderRequest request);

  Future<Result<void>> addProviderService(
    String providerId,
    CreateProviderServiceRequest request,
  );

  Future<Result<ProviderDocumentModel>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required ProviderDocumentFile file,
  });

  void clear();
}
