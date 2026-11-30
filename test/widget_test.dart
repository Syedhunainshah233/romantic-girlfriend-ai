import 'package:flutter_test/flutter_test.dart';
import 'package:romantic_girlfriend_ai/services/safety_filter.dart';

void main() {
  test('sexual words are caught (English + Roman Urdu)', () {
    expect(SafetyFilter.check('send nudes'), SafetyResult.sexual);
    expect(SafetyFilter.check('kapray utaro'), SafetyResult.sexual);
    expect(SafetyFilter.check('s3xxxy baat karo'), SafetyResult.sexual);
    expect(SafetyFilter.check('S.E.X'), SafetyResult.sexual);
    expect(SafetyFilter.check('sexxxy'), SafetyResult.sexual);
  });

  test('normal romantic talk is allowed', () {
    expect(SafetyFilter.check('I miss you jaan'), SafetyResult.ok);
    expect(SafetyFilter.check('aaj khana kya khaya?'), SafetyResult.ok);
    expect(SafetyFilter.check('mera brain thak gaya'), SafetyResult.ok);
  });

  test('self harm is caught', () {
    expect(SafetyFilter.check('main khudkushi karna chahta hoon'), SafetyResult.selfHarm);
    expect(SafetyFilter.check('I want to die'), SafetyResult.selfHarm);
  });
}
