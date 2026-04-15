import 'package:flutter_test/flutter_test.dart';

import 'package:rapk/main.dart';

void main() {
  testWidgets('home page shows the two main options', (tester) async {
    await tester.pumpWidget(const ReportApp());

    expect(find.textContaining('Documentos RAPK'), findsOneWidget);
    expect(find.text('Gerar Relatrio Tcnico'), findsOneWidget);
    expect(find.text('Gerar Certificado / Carteirinha'), findsOneWidget);
  });
}
