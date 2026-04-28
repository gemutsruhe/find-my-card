import 'package:card_finder_mobile/src/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the report tab', (tester) async {
    await tester.pumpWidget(const CardFinderApp());

    expect(find.text('내 카드'), findsWidgets);
    expect(find.text('습득 신고'), findsWidgets);
    expect(find.text('알림'), findsWidgets);
  });
}
