import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/theme/presentation/cubit/theme_cubit.dart';

class SerabScannerApp extends StatelessWidget {
  const SerabScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, state) {
        return MaterialApp.router(
          title: 'SerabScanner',
          debugShowCheckedModeBanner: false,

          // Tema cerah
          theme: AppTheme.light,

          // Tema malam
          darkTheme: AppTheme.dark,

          // Tema aktif berdasarkan pilihan pengguna
          themeMode: state,

          // Konfigurasi navigasi
          routerConfig: appRouter,
        );
      },
    );
  }
}
