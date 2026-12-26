import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user_data.dart';
import '../../domain/repositories/onboarding_repository.dart';

/// The calorie and macro targets the user set during onboarding.
///
/// A null state means no targets are stored yet - onboarding not finished, or
/// the stored record could not be read. The home screen shows that as an
/// unknown goal instead of inventing one.
class UserTargetsCubit extends Cubit<UserData?> {
  final OnboardingRepository _repository;

  UserTargetsCubit(this._repository) : super(null);

  Future<void> load() async {
    final result = await _repository.getUserData();
    if (isClosed) return;
    result.match((_) => emit(null), (userData) => emit(userData));
  }
}
