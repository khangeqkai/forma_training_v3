import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_deletion_state_entity.freezed.dart';

@freezed
class AccountDeletionStateEntity with _$AccountDeletionStateEntity {
  const factory AccountDeletionStateEntity({
    @Default(false) bool isLoading,
    @Default('') String confirmationText,
    @Default(false) bool isConfirmationValid,
    @Default(false) bool showFirstDialog,
    String? error,
  }) = _AccountDeletionStateEntity;

  const AccountDeletionStateEntity._();
}