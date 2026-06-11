import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scout/core/di/injection_container.dart';
import 'package:scout/core/theme/app_theme.dart';
import 'package:scout/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:scout/app_shell.dart';

void main() {
  testWidgets('App launches and shows splash screen', (WidgetTester tester) async {
    await initDependencies();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(create: (_) => sl<AuthBloc>()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const AppShell(),
        ),
      ),
    );
    expect(find.byType(AppShell), findsOneWidget);
  });
}
