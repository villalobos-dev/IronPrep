import 'package:flutter/foundation.dart';

import '../data/profile_repository.dart';
import '../domain/tupper_targets.dart';
import '../domain/user_profile.dart';

/// Gives the profile of the user to every module.
class ProfileNotifier extends ChangeNotifier {
  ProfileNotifier(this._repository);

  final ProfileRepository _repository;

  UserProfile? _profile;
  bool _isLoaded = false;

  /// False until [load] ends. Until then a null [profile] means nothing.
  bool get isLoaded => _isLoaded;

  /// Null when the user has no profile yet.
  UserProfile? get profile => _profile;

  /// What each tupper must contain, or null when there is no [profile].
  TupperTargets? get tupperTargets => switch (_profile) {
    final profile? => TupperTargets.fromProfile(profile),
    null => null,
  };

  Future<void> load() async {
    _profile = await _repository.load();
    _isLoaded = true;
    notifyListeners();
  }

  /// Keeps the old [profile] when the database cannot save the new one.
  Future<void> save(UserProfile profile) async {
    await _repository.save(profile);
    _profile = profile;
    notifyListeners();
  }
}
