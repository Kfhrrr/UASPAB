import 'package:local_auth/local_auth.dart';

class BiometricService {
  static final LocalAuthentication _auth = LocalAuthentication();

  static Future<bool> authenticate() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;

      final isSupported = await _auth.isDeviceSupported();

      if (!canCheck || !isSupported) {
        return false;
      }

      return await _auth.authenticate(
        localizedReason: 'Verifikasi sidik jari untuk masuk',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (e) {
      return false;
    }
  }
}
