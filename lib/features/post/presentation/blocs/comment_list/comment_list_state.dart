part of 'comment_list_bloc.dart';

typedef CommentListState = SealedClassState<Failure, CommentListStateModel>;

typedef CommentListInitial = SealedClassInitial<Failure, CommentListStateModel>;
typedef CommentListLoadInProgress =
    SealedClassLoadInProgress<Failure, CommentListStateModel>;
typedef CommentListLoadSuccess =
    SealedClassLoadSuccess<Failure, CommentListStateModel>;
typedef CommentListLoadFailure =
    SealedClassLoadFailure<Failure, CommentListStateModel>;

class CommentListStateModel extends Equatable {
  const CommentListStateModel({
    this.comments = const [],
    this.hasReachedMax = false,
    this.transientFailure,
    this.isSubmitting = false,
  });

  final List<CommentDisplay> comments;
  final bool hasReachedMax;
  final Failure? transientFailure;
  final bool isSubmitting;

  @override
  List<Object?> get props => [
    comments,
    hasReachedMax,
    transientFailure,
    isSubmitting,
  ];

  CommentListStateModel copyWith({
    List<CommentDisplay>? comments,
    bool? hasReachedMax,
    Failure? Function()? transientFailure,
    bool? isSubmitting,
  }) {
    return CommentListStateModel(
      comments: comments ?? this.comments,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      transientFailure: transientFailure != null
          ? transientFailure()
          : this.transientFailure,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}
