import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';
import 'package:my_madec/features/auth/presentation/pages/reset_password_page.dart';

class _FakeAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuthBloc() : super(const AuthState());
}

GoRouter _router(String initial) => GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: '/reset-password',
          builder: (context, state) => ResetPasswordPage(
            initialToken: state.uri.queryParameters['token'],
          ),
        ),
      ],
    );

Future<void> _pump(WidgetTester tester, GoRouter router) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    BlocProvider<AuthBloc>(
      create: (_) => _FakeAuthBloc(),
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _submitEmpty(WidgetTester tester) async {
  await tester.tap(find.byType(ElevatedButton));
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late String codeRequired;
  late String fillAll;

  setUpAll(() async {
    await AppStrings.load();
    codeRequired = AppStrings.I.get('auth_reset_code_required');
    fillAll = AppStrings.I.get('auth_reset_fill_all');
  });

  testWidgets('cold start with token: field hidden, no "code required"',
      (tester) async {
    await _pump(tester, _router('/reset-password?token=TEST1234567890123456'));
    expect(find.byType(TextField), findsNWidgets(2));
    await _submitEmpty(tester);
    expect(find.text(codeRequired), findsNothing);
    expect(find.text(fillAll), findsOneWidget);
  });

  testWidgets('screen already open, link arrives: token is taken',
      (tester) async {
    final router = _router('/reset-password');
    await _pump(tester, router);
    expect(find.byType(TextField), findsNWidgets(3));

    router.go('/reset-password?token=TEST1234567890123456');
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(2));
    await _submitEmpty(tester);
    expect(find.text(codeRequired), findsNothing);
    expect(find.text(fillAll), findsOneWidget);
  });

  testWidgets('code typed by hand is replaced by the link token',
      (tester) async {
    final router = _router('/reset-password');
    await _pump(tester, router);
    await tester.enterText(find.byType(TextField).first, 'OLDCODE');
    router.go('/reset-password?token=NEWTOKEN1234567890123');
    await tester.pumpAndSettle();
    await _submitEmpty(tester);
    expect(find.text(codeRequired), findsNothing);
  });

  testWidgets('without token, submit still asks for the code', (tester) async {
    await _pump(tester, _router('/reset-password'));
    await _submitEmpty(tester);
    expect(find.text(codeRequired), findsOneWidget);
  });
}
