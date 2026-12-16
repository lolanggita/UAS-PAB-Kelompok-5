// Uji widget dasar. File ini sengaja disediakan agar `flutter create .`
// tidak membuat widget_test.dart bawaan yang merujuk ke MyApp.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jejak_karbon/core/utils/validators.dart';
import 'package:jejak_karbon/core/widgets/common.dart';

void main() {
  testWidgets('EmptyState menampilkan pesan', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyState(icon: Icons.inbox, message: 'Belum ada data'),
        ),
      ),
    );
    expect(find.text('Belum ada data'), findsOneWidget);
    expect(find.byIcon(Icons.inbox), findsOneWidget);
  });

  testWidgets('Form menolak jumlah negatif (TC-05)', (tester) async {
    final key = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: key,
            child: TextFormField(
              initialValue: '-2',
              validator: (v) => Validators.amount(v, 'km'),
            ),
          ),
        ),
      ),
    );
    expect(key.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Jumlah harus lebih dari 0'), findsOneWidget);
  });
}
