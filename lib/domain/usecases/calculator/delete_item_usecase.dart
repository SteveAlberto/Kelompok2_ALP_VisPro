import 'package:c_metric/data/repositories/emission_repository.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/results/action_result.dart';

class DeleteItemUseCase {
  final EmissionRepository emissionRepository;

  const DeleteItemUseCase({required this.emissionRepository});

  Future<ActionResult<ItemMutationResult>> call({required int itemId}) async {
    if (itemId <= 0) {
      return ActionResult.failure('Data tidak ditemukan atau sudah dihapus.');
    }
    return emissionRepository.deleteItem(itemId: itemId);
  }
}
