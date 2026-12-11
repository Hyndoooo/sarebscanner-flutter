import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../theme/presentation/cubit/theme_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is Authenticated) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final screenHeight = MediaQuery.sizeOf(context).height;
                  final isSmallScreen = screenHeight < 700;
                  final isLargeScreen = screenHeight >= 800;
                  final horizontalPadding =
                      isSmallScreen ? 12.0 : (isLargeScreen ? 20.0 : 16.0);
                  final sectionGap =
                      isSmallScreen ? 8.0 : (isLargeScreen ? 18.0 : 14.0);
                  final labelGap = isSmallScreen ? 4.0 : 8.0;
                  final avatarDiameter =
                      isSmallScreen ? 56.0 : (isLargeScreen ? 86.0 : 76.0);
                  final profilePadding =
                      isSmallScreen ? 10.0 : (isLargeScreen ? 20.0 : 16.0);

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      isSmallScreen ? 8 : 12,
                      horizontalPadding,
                      isSmallScreen ? 16 : 20,
                    ),
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: EdgeInsets.all(profilePadding),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer
                                    .withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: avatarDiameter,
                                    height: avatarDiameter,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          Theme.of(context).colorScheme.surface,
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: state.user.photoUrl != null &&
                                            state.user.photoUrl!.isNotEmpty
                                        ? Image.network(
                                            state.user.photoUrl!,
                                            width: avatarDiameter,
                                            height: avatarDiameter,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return Icon(
                                                Icons.person,
                                                size: avatarDiameter * 0.56,
                                              );
                                            },
                                          )
                                        : Icon(
                                            Icons.person,
                                            size: avatarDiameter * 0.56,
                                          ),
                                  ),
                                  SizedBox(
                                    height: isSmallScreen ? 6 : 10,
                                  ),
                                  Text(
                                    state.user.fullName.trim().isNotEmpty
                                        ? state.user.fullName
                                        : 'Pengguna',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 17 : 19,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(
                                    height: isSmallScreen ? 2 : 4,
                                  ),
                                  Text(
                                    state.user.email.trim().isNotEmpty
                                        ? state.user.email
                                        : '-',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 12 : 13,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                  SizedBox(
                                    height: isSmallScreen ? 6 : 10,
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: isSmallScreen ? 5 : 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Theme.of(context).colorScheme.surface,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.verified_user_outlined,
                                          size: 15,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          'Google Account',
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: sectionGap),
                            const Text(
                              'Tampilan',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: labelGap),
                            Card(
                              elevation: 0,
                              margin: EdgeInsets.zero,
                              child: BlocBuilder<ThemeCubit, ThemeMode>(
                                builder: (context, themeMode) {
                                  final isDark = themeMode == ThemeMode.dark;

                                  return RadioGroup<ThemeMode>(
                                    groupValue: themeMode,
                                    onChanged: (value) {
                                      if (value != null) {
                                        context
                                            .read<ThemeCubit>()
                                            .setThemeMode(value);
                                      }
                                    },
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ListTile(
                                          dense: isSmallScreen,
                                          visualDensity: isSmallScreen
                                              ? VisualDensity.compact
                                              : null,
                                          leading: Icon(
                                            Icons.light_mode_outlined,
                                            color: !isDark
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .primary
                                                : null,
                                          ),
                                          title: const Text('Mode Cerah'),
                                          trailing: const Radio<ThemeMode>(
                                            value: ThemeMode.light,
                                          ),
                                          onTap: () {
                                            context
                                                .read<ThemeCubit>()
                                                .setThemeMode(
                                                  ThemeMode.light,
                                                );
                                          },
                                        ),
                                        const Divider(height: 1),
                                        ListTile(
                                          dense: isSmallScreen,
                                          visualDensity: isSmallScreen
                                              ? VisualDensity.compact
                                              : null,
                                          leading: Icon(
                                            Icons.dark_mode_outlined,
                                            color: isDark
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .primary
                                                : null,
                                          ),
                                          title: const Text('Mode Gelap'),
                                          trailing: const Radio<ThemeMode>(
                                            value: ThemeMode.dark,
                                          ),
                                          onTap: () {
                                            context
                                                .read<ThemeCubit>()
                                                .setThemeMode(
                                                  ThemeMode.dark,
                                                );
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: sectionGap),
                            const Text(
                              'Tentang',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: labelGap),
                            Card(
                              elevation: 0,
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                dense: isSmallScreen,
                                visualDensity: isSmallScreen
                                    ? VisualDensity.compact
                                    : null,
                                leading: const Icon(Icons.info_outline),
                                title: const Text('Tentang SarebScanner'),
                                subtitle: isSmallScreen
                                    ? null
                                    : const Text(
                                        'Informasi mengenai aplikasi',
                                      ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  showAboutDialog(
                                    context: context,
                                    applicationName: 'SarebScanner',
                                    applicationLegalese:
                                        'Aplikasi analisis dan klasifikasi mutu beras.',
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: sectionGap),
                            OutlinedButton.icon(
                              onPressed: () {
                                context
                                    .read<AuthBloc>()
                                    .add(const AuthLogoutRequested());
                                context.go('/login');
                              },
                              icon: const Icon(Icons.logout),
                              label: const Text('Keluar'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                minimumSize: Size(
                                  double.infinity,
                                  isSmallScreen ? 40 : 48,
                                ),
                                side: const BorderSide(
                                  color: Colors.red,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: isSmallScreen ? 6 : 8,
                            ),
                            Center(
                              child: Text(
                                'SarebScanner',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }

            if (state is AuthLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            return const Center(
              child: Text('Data pengguna tidak tersedia'),
            );
          },
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: NavigationBar(
        selectedIndex: 2,
        onDestinationSelected: (index) {
          if (index == 0) {
            context.go('/home');
          } else if (index == 1) {
            context.go('/history');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
