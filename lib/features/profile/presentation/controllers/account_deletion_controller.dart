import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/account_deletion_state_entity.dart';
import '../../domain/usecases/delete_account_usecase.dart';
import '../providers/account_deletion_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/services/error_handler.dart';
import '../../../../powersync.dart' as powersync;

part 'account_deletion_controller.g.dart';

@riverpod
class AccountDeletionController extends _$AccountDeletionController {
  late final DeleteAccountUsecase _deleteAccountUsecase;

  @override
  AccountDeletionStateEntity build() {
    _initUseCase();
    return const AccountDeletionStateEntity();
  }

  void _initUseCase() {
    final repository = ref.read(accountDeletionRepositoryProvider);
    _deleteAccountUsecase = DeleteAccountUsecase(repository);
  }

  void showFirstDialog() {
    state = state.copyWith(
      showFirstDialog: true,
      showSecondDialog: false,
      error: null,
    );
  }

  void hideDialogs() {
    state = state.copyWith(
      showFirstDialog: false,
      showSecondDialog: false,
      confirmationText: '',
      isConfirmationValid: false,
      error: null,
    );
  }

  void updateConfirmationText(String text) {
    final trimmedText = text.trim();
    final isValid = trimmedText.toLowerCase() == 'delete me';
    
    state = state.copyWith(
      confirmationText: text,
      isConfirmationValid: isValid,
      error: null,
    );
  }

  void proceedToSecondDialog() {
    if (state.canProceedToSecondDialog) {
      state = state.copyWith(
        showFirstDialog: false,
        showSecondDialog: true,
        error: null,
      );
    }
  }

  void goBackToFirstDialog() {
    state = state.copyWith(
      showFirstDialog: true,
      showSecondDialog: false,
      error: null,
    );
  }

  Future<void> deleteAccount() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // 1. Delete account data from Supabase (while authenticated)
      final result = await _deleteAccountUsecase();

      final failure = result.fold((failure) => failure, (_) => null);
      if (failure != null) {
        state = state.copyWith(
          isLoading: false,
          error: ErrorHandler.getFailureMessage(failure),
        );
        return;
      }

      // 2. The account is gone, so its unsynced changes have nowhere to go:
      // clear this device and sign out. Awaited, so the dialog only closes
      // once this has finished and can show a failure.
      final auth = ref.read(authControllerProvider.notifier);
      try {
        await powersync.logout(discardUnsyncedChanges: true);
        auth.clearAuthenticationState();
        state = const AccountDeletionStateEntity();
      } catch (logoutError) {
        // Account deleted but this device is not cleared: leave the signed-in
        // screen anyway and say what happened.
        auth.clearAuthenticationState();
        state = state.copyWith(
          isLoading: false,
          error: 'Account deleted but logout failed. Please restart the app.',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to delete account: ${e.toString()}',
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}