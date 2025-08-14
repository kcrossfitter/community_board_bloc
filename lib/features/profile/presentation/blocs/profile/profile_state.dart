part of 'profile_bloc.dart';

typedef ProfileState = SealedClassState<Failure, Profile>;

typedef ProfileInitial = SealedClassInitial<Failure, Profile>;
typedef ProfileLoadInProgress = SealedClassLoadInProgress<Failure, Profile>;
typedef ProfileLoadSuccess = SealedClassLoadSuccess<Failure, Profile>;
typedef ProfileLoadFailure = SealedClassLoadFailure<Failure, Profile>;
