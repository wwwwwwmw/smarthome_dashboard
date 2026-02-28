import '../repositories/firebase_device_repository.dart';
import '../repositories/i_device_repository.dart';
import '../repositories/mock_device_repository.dart';

/// Backend selector.
enum RepositoryBackend { mock, firebase }

/// Central configuration to choose which [IDeviceRepository] to use.
///
/// Change [backend] to [RepositoryBackend.firebase] once Firebase is
/// configured (keys, `google-services.json`, etc.).
class RepositoryConfig {
  /// Active backend – defaults to mock.
  static const RepositoryBackend backend = RepositoryBackend.mock;

  /// Factory that returns the correct repository.
  static IDeviceRepository createRepository() {
    switch (backend) {
      case RepositoryBackend.mock:
        return MockDeviceRepository();
      case RepositoryBackend.firebase:
        return FirebaseDeviceRepository();
    }
  }
}
