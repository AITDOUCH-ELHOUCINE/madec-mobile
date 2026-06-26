import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_madec/features/cart/domain/repositories/cart_repository.dart';
import 'package:my_madec/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:my_madec/features/promotions/presentation/pages/promotions_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PromotionsPage loads mock data without crashing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => CartBloc(CartRepository()),
          child: const PromotionsPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(PromotionsPage), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
