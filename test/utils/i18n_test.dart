import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/utils/i18n.dart';

void main() {
  tearDown(() => appLanguage = AppLanguage.pt);

  test('PT por omissão', () {
    expect(tr('Olá', 'Hello'), 'Olá');
  });

  test('EN depois de mudar o idioma', () {
    appLanguage = AppLanguage.en;
    expect(tr('Olá', 'Hello'), 'Hello');
  });

  test('fromCode', () {
    expect(AppLanguage.fromCode('en'), AppLanguage.en);
    expect(AppLanguage.fromCode('pt'), AppLanguage.pt);
    expect(AppLanguage.fromCode(null), AppLanguage.pt);
    expect(AppLanguage.fromCode('xx'), AppLanguage.pt);
  });

  test('code', () {
    expect(AppLanguage.pt.code, 'pt');
    expect(AppLanguage.en.code, 'en');
  });
}
