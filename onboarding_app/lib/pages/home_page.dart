import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/prefs_service.dart';
import '../services/theme_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _logout(BuildContext context) async {
    await PrefsService.clearSession();
    if (!context.mounted) return;
    context.go('/login');
  }

  Future<void> _reset(BuildContext context) async {
    await PrefsService.resetAll();
    themeMode.value = ThemeMode.light; 
    if (!context.mounted) return;
    context.go('/onboarding');
  }

  Future<void> _ubahTema(bool gelap) async {
    themeMode.value = gelap ? ThemeMode.dark : ThemeMode.light;
    await PrefsService.setDarkMode(gelap);
  }

  @override
  Widget build(BuildContext context) {
    final nama = PrefsService.getUsername() ?? '-';
    final loginAt = PrefsService.getLoginAt();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Logout',
              style: IconButton.styleFrom(
                backgroundColor: scheme.surfaceContainerHighest,
              ),
              icon: const Icon(Icons.logout_rounded),
              onPressed: () => _logout(context),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF143D35), Color(0xFF267462)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.white,
                      child: Text(
                        nama[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 32,
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, $nama!',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 6),
                          if (loginAt != null)
                            Text(
                              'Login sejak ${loginAt.toLocal()}'
                                  .split('.')
                                  .first,
                              style: const TextStyle(color: Colors.white70),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: ValueListenableBuilder<ThemeMode>(
                  valueListenable: themeMode,
                  builder: (context, mode, _) => SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_rounded),
                    title: const Text(
                      'Mode gelap',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text('Sesuaikan tampilan aplikasi'),
                    value: mode == ThemeMode.dark,
                    onChanged: _ubahTema,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: ListTile(
                  leading: const Icon(Icons.restart_alt_rounded),
                  title: const Text(
                    'Reset semua data',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Kembali ke proses onboarding'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _reset(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
