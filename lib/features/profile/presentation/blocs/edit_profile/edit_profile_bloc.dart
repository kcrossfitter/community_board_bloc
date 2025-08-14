import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/sealed_class_state.dart';
import '../../../domain/usecases/update_profile_usecase.dart';
import '../../../../../core/domain/bus/profile_event_bus.dart';

part 'edit_profile_event.dart';
part 'edit_profile_state.dart';

@injectable
class EditProfileBloc extends Bloc<EditProfileEvent, EditProfileState> {
  EditProfileBloc({
    required UpdateProfileUseCase updateProfileUseCase,
    required ProfileEventBus profileEventBus,
  }) : _updateProfileUseCase = updateProfileUseCase,
       _profileEventBus = profileEventBus,
       super(const EditProfileInitial()) {
    on<EditProfileSubmitted>(_onEditProfileSubmitted);
  }

  final UpdateProfileUseCase _updateProfileUseCase;
  final ProfileEventBus _profileEventBus;

  Future<void> _onEditProfileSubmitted(
    EditProfileSubmitted event,
    Emitter<EditProfileState> emit,
  ) async {
    emit(const EditProfileLoadInProgress());

    final result = await _updateProfileUseCase(
      UpdateProfileParams(
        userId: event.userId,
        username: event.username,
        originalAvatarUrl: event.originalAvatarUrl,
        newAvatarFile: event.newAvatarFile,
        avatarWasRemoved: event.avatarWasRemoved,
      ),
    );

    result.fold(
      (failure) {
        emit(EditProfileLoadFailure(failure: failure));
      },
      (updatedProfile) {
        /// profile update에 성공했을 때, profile update가 성공했음을 방송
        /// broadcase 할 때 update된 profile을 전송
        ///
        _profileEventBus.add(ProfileUpdatedDispatched(profile: updatedProfile));

        emit(const EditProfileLoadSuccess(data: null));
      },
    );
  }
}
