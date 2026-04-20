import 'package:get/get.dart';
import 'package:umeed_app/data/models/user_model.dart';
import 'package:umeed_app/data/repositories/auth_repository_impl.dart';
import 'package:umeed_app/app/routes.dart';
import 'package:umeed_app/core/utils/snackbar_utils.dart';
import 'package:umeed_app/data/services/activity_logger_service.dart';
import 'package:umeed_app/data/services/dashboard_sync_service.dart';

class UserController extends GetxController {
  static UserController get to => Get.find();

  final AuthRepositoryImpl _authRepository;

  final Rx<UserModel?> _user = Rx<UserModel?>(null);
  UserModel? get user => _user.value;
  Rx<UserModel?> get rxUser => _user;

  UserController(this._authRepository);

  @override
  void onInit() {
    super.onInit();
    loadCurrentUser();
  }

  Future<void> loadCurrentUser() async {
    final result = await _authRepository.getCurrentUser();
    result.fold(
      (failure) => _user.value = null,
      (userModel) {
        _user.value = userModel;
        _onUserSynced(userModel.uid);
      },
    );
  }

  void setUser(UserModel? user) {
    _user.value = user;
    if (user != null) {
      _onUserSynced(user.uid);
    }
  }

  void _onUserSynced(String uid) {
    ActivityLoggerService.instance.setUserId(uid);
    ActivityLoggerService.instance.logActivity('user_login');
    DashboardSyncService.instance.syncOnLogin(uid);
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
      _user.value = null;
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      SnackbarUtils.showError("Error", "Logout failed: $e");
    }
  }
}
