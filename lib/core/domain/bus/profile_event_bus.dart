import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../features/profile/domain/entities/profile.dart';

sealed class ProfileBusEvent extends Equatable {
  const ProfileBusEvent();

  @override
  List<Object> get props => [];
}

final class ProfileUpdatedDispatched extends ProfileBusEvent {
  const ProfileUpdatedDispatched({required this.profile});

  final Profile profile;

  @override
  List<Object> get props => [profile];
}

@singleton
class ProfileEventBus {
  final _controller = StreamController<ProfileBusEvent>.broadcast();

  Stream<ProfileBusEvent> get stream => _controller.stream;

  void add(ProfileBusEvent event) {
    _controller.add(event);
  }

  @disposeMethod
  void dispose() {
    _controller.close();
  }
}
