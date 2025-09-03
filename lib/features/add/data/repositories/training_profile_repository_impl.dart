import '../../domain/entities/training_profile_entity.dart';
import '../../domain/repositories/training_profile_repository.dart';
import '../../domain/services/training_profile_order_service.dart';
import '../datasources/training_profile_local_datasource.dart';

/// Implementation of TrainingProfileRepository using local data source
class TrainingProfileRepositoryImpl implements TrainingProfileRepository {
  final TrainingProfileOrderService _orderService;

  const TrainingProfileRepositoryImpl({
    required TrainingProfileOrderService orderService,
  }) : _orderService = orderService;

  @override
  Future<List<TrainingProfileEntity>> getTrainingProfiles() async {
    try {
      // Get saved order from local storage
      final savedOrder = await TrainingProfileLocalDataSource.getTrainingProfileOrder();
      
      // Validate and sanitize the saved order
      final validatedOrder = _orderService.validateAndSanitizeOrder(savedOrder);
      
      // Convert ordered IDs to profile entities
      return _orderService.orderedIdsToProfiles(validatedOrder);
    } catch (e) {
      // If anything fails, return default profiles
      return TrainingProfileEntity.defaultProfiles;
    }
  }

  @override
  Future<bool> saveTrainingProfileOrder(List<TrainingProfileEntity> profiles) async {
    try {
      // Convert profiles to ordered ID list
      final orderedIds = _orderService.profilesToOrderedIds(profiles);
      
      // Validate the order before saving
      if (!_orderService.isValidProfileOrder(orderedIds)) {
        return false;
      }
      
      // Save to local storage
      await TrainingProfileLocalDataSource.setTrainingProfileOrder(orderedIds);
      
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> resetToDefaultOrder() async {
    try {
      await TrainingProfileLocalDataSource.clearTrainingProfileOrder();
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> hasCustomOrder() async {
    try {
      return await TrainingProfileLocalDataSource.hasCustomOrder();
    } catch (e) {
      return false;
    }
  }
}