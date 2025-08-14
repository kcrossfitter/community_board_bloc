part of 'post_detail_bloc.dart';

typedef PostDetailState = SealedClassState<Failure, PostDisplay>;

typedef PostDetailInitial = SealedClassInitial<Failure, PostDisplay>;
typedef PostDetailLoadInProgress =
    SealedClassLoadInProgress<Failure, PostDisplay>;
typedef PostDetailLoadSuccess = SealedClassLoadSuccess<Failure, PostDisplay>;
typedef PostDetailLoadFailure = SealedClassLoadFailure<Failure, PostDisplay>;
