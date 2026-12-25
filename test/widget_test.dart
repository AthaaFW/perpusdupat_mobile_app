import 'package:flutter_test/flutter_test.dart';
import 'package:perpusdupat_app/core/app_config.dart';

void main() {
  test('normalizeBaseUrl trims trailing slashes and adds http scheme', () {
    expect(
      AppConfig.normalizeBaseUrl('192.168.1.10:8000///'),
      'http://192.168.1.10:8000',
    );
    expect(
      AppConfig.normalizeBaseUrl('https://perpus.example.com/'),
      'https://perpus.example.com',
    );
  });
}
