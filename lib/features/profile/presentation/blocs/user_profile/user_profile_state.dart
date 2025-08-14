part of 'user_profile_bloc.dart';

typedef UserProfileState = SealedClassState<Failure, Profile>;

typedef UserProfileInitial = SealedClassInitial<Failure, Profile>;
typedef UserProfileLoadInProgress = SealedClassLoadInProgress<Failure, Profile>;
typedef UserProfileLoadSuccess = SealedClassLoadSuccess<Failure, Profile>;
typedef UserProfileLoadFailure = SealedClassLoadFailure<Failure, Profile>;
