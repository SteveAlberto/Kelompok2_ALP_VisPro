import 'package:c_metric/data/repositories/emission_repository.dart';
import 'package:c_metric/domain/models/emission_factor.dart';
import 'package:c_metric/domain/results/action_result.dart';

class LoadFactorsUseCase {
  final EmissionRepository emissionRepository;

  const LoadFactorsUseCase({required this.emissionRepository});

  Future<ActionResult<List<EmissionFactor>>> call({int? categoryId}) async {
    if (categoryId != null && (categoryId < 1 || categoryId > 15)) {
      return ActionResult.failure('Kategori yang dipilih tidak sesuai.');
    }
    return emissionRepository.getFactors(categoryId: categoryId);
  }
}
