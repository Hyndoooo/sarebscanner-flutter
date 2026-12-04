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
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is Authenticated) {
            final user = state.user;

            final name =
                user.fullName.trim().isNotEmpty ? user.fullName : 'Pengguna';

            final email = user.email.trim().isNotEmpty ? user.email : '-';

            final photoUrl = user.photoUrl;

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // PROFILE HEADER
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 43,
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        child: ClipOval(
                          child: photoUrl != null && photoUrl.isNotEmpty
                              ? Image.network(
                                  photoUrl,
                                  width: 86,
                                  height: 86,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.person,
                                      size: 48,
                                    );
                                  },
                                )
                              : const Icon(
                                  Icons.person,
                                  size: 48,
                                ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        email,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 15,
                              color: Theme.of(context).colorScheme.primary,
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

                const SizedBox(height: 28),

                // THEME SECTION
                const Text(
                  'Tampilan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),

                Card(
                  elevation: 0,
                  child: BlocBuilder<ThemeCubit, ThemeMode>(
                    builder: (context, themeMode) {
                      final isDark = themeMode == ThemeMode.dark;

                      return Column(
                        children: [
                          ListTile(
                            leading: Icon(
                              Icons.light_mode_outlined,
                              color: !isDark
                                  ? Theme.of(context).colorScheme.primary
                                  : null,
                            ),
                            title: const Text('Mode Cerah'),
                            trailing: Radio<ThemeMode>(
                              value: ThemeMode.light,
                              groupValue: themeMode,
                              onChanged: (value) {
                                if (value != null) {
                                  context
                                      .read<ThemeCubit>()
                                      .setThemeMode(value);
                                }
                              },
                            ),
                            onTap: () {
                              context
                                  .read<ThemeCubit>()
                                  .setThemeMode(ThemeMode.light);
                            },
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: Icon(
                              Icons.dark_mode_outlined,
                              color: isDark
                                  ? Theme.of(context).colorScheme.primary
                                  : null,
                            ),
                            title: const Text('Mode Malam'),
                            trailing: Radio<ThemeMode>(
                              value: ThemeMode.dark,
                              groupValue: themeMode,
                              onChanged: (value) {
                                if (value != null) {
                                  context
                                      .read<ThemeCubit>()
                                      .setThemeMode(value);
                                }
                              },
                            ),
                            onTap: () {
                              context
                                  .read<ThemeCubit>()
                                  .setThemeMode(ThemeMode.dark);
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),

                const SizedBox(height: 28),

                // ABOUT SECTION
                const Text(
                  'Tentang',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),

                Card(
                  elevation: 0,
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('Tentang SarebScanner'),
                    subtitle: const Text(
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

                const SizedBox(height: 28),

                // LOGOUT
                OutlinedButton.icon(
                  onPressed: () {
                    context.read<AuthBloc>().add(const AuthLogoutRequested());

                    context.go('/login');
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Keluar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    side: const BorderSide(color: Colors.red),
                  ),
                ),

                const SizedBox(height: 20),

                Center(
                  child: Text(
                    'SarebScanner',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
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
