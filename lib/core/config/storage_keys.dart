/// The keys this app stores in SharedPreferences.
///
/// One constant per key, so the code that writes a value and the code that
/// reads it cannot drift apart.
abstract class StorageKeys {
  static const String onboardingComplete = 'onboarding_complete';
  static const String userData = 'userData';
}
