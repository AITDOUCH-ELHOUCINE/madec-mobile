import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_madec/features/home/domain/repositories/home_repository.dart';
import 'package:my_madec/features/home/presentation/bloc/home_bloc.dart';
import 'package:my_madec/features/home/presentation/bloc/home_event.dart';
import 'package:my_madec/features/home/presentation/pages/home_page.dart';

class _FakeHomeRepository implements HomeRepository {
  @override
  Future<HomeData> loadHome() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return const HomeData(
      promotions: [],
      liquidations: [],
      newArrivals: [],
      frequentPurchases: [],
      categories: [],
      recentOrders: [],
    );
  }
}

void main() {
  testWidgets('HomePage does not crash while data is loading', (tester) async {
    final bloc = HomeBloc(_FakeHomeRepository())..add(HomeLoadRequested());

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bloc,
          child: const HomePage(),
        ),
      ),
    );

    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.takeException(), isNull);
    expect(find.byType(HomePage), findsOneWidget);
  });
}
