/// Notifications. Responsable : M6.
abstract class NotificationService {
  Future<void> init();

  Future<void> show({required String title, required String body});
}
