import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suivi_habitudes/viewmodels/profile_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('enregistre le prénom localement et le recharge', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final profile = ProfileViewModel(preferences);

    expect(profile.hasName, isFalse);
    expect(await profile.saveName(' Grace '), isTrue);
    expect(profile.name, 'Grace');

    final reloaded = ProfileViewModel(preferences);
    expect(reloaded.name, 'Grace');
  });

  test('refuse un nom vide', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final profile = ProfileViewModel(preferences);

    expect(await profile.saveName('   '), isFalse);
    expect(profile.hasName, isFalse);
  });
}
