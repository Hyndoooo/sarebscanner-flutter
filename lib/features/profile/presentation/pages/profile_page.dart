import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profil Saya')),
    body: ListView(padding: const EdgeInsets.all(22), children: [
      const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 42)),
      const SizedBox(height: 12),
      const Center(child: Text('Pengguna SerabScanner', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
      const Center(child: Text('pengguna@email.com', style: TextStyle(color: Colors.black54))),
      const SizedBox(height: 28),
      const ListTile(leading: Icon(Icons.person_outline), title: Text('Data Akun'), trailing: Icon(Icons.chevron_right)),
      const ListTile(leading: Icon(Icons.settings_outlined), title: Text('Pengaturan'), trailing: Icon(Icons.chevron_right)),
      const ListTile(leading: Icon(Icons.help_outline), title: Text('Bantuan'), trailing: Icon(Icons.chevron_right)),
      const SizedBox(height: 20),
      OutlinedButton.icon(onPressed: () {
        context.read<AuthBloc>().add(const AuthLogoutRequested());
        context.go('/login');
      }, icon: const Icon(Icons.logout), label: const Text('Keluar')),
    ]),
    bottomNavigationBar: NavigationBar(selectedIndex: 2, onDestinationSelected: (i) { if (i == 0) context.go('/home'); if (i == 1) context.go('/history'); }, destinations: const [
      NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Beranda'),
      NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
    ]),
  );
}
