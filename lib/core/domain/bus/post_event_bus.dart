import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../features/post/domain/entities/post_display.dart';

sealed class PostBusEvent extends Equatable {
  const PostBusEvent();

  @override
  List<Object> get props => [];
}

final class PostCreatedDispatched extends PostBusEvent {
  const PostCreatedDispatched({required this.post});

  final PostDisplay post;

  @override
  List<Object> get props => [post];
}

final class PostUpdatedDispatched extends PostBusEvent {
  const PostUpdatedDispatched({required this.post});

  final PostDisplay post;

  @override
  List<Object> get props => [post];
}

final class PostDeletedDispatched extends PostBusEvent {
  const PostDeletedDispatched({required this.postId});

  final String postId;

  @override
  List<Object> get props => [postId];
}

@singleton
class PostEventBus {
  final _controller = StreamController<PostBusEvent>.broadcast();

  Stream<PostBusEvent> get stream => _controller.stream;

  void add(PostBusEvent event) {
    _controller.add(event);
  }

  @disposeMethod
  void dispose() {
    _controller.close();
  }
}
