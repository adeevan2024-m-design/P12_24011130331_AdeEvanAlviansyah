import 'package:flutter/material.dart';

import 'latihan71_http/post_list_screen.dart';
import 'latihan72_dio/post_list_dio_screen.dart';
import 'latihan73_upload/profile_screen.dart';
import 'latihan83_offline/offline_post_list_screen.dart';

class _MenuItem {
  const _MenuItem(
    this.number,
    this.label,
    this.icon,
    this.title,
    this.subtitle,
    this.color,
    this.page,
  );

  final String number;
  final String label;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Widget page;
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final menu = <_MenuItem>[
      const _MenuItem(
        '01',
        'HTTP + FUTUREBUILDER',
        Icons.article_rounded,
        'Ambil berita dari API',
        'Tampilkan daftar, detail post, dan profil penulis dengan package http.',
        Color(0xFF4979C7),
        PostListScreen(),
      ),
      const _MenuItem(
        '02',
        'DIO + RIVERPOD',
        Icons.sync_alt_rounded,
        'Kelola data post',
        'Pelajari Repository Pattern, operasi CRUD, dan infinite scroll.',
        Color(0xFF27816C),
        PostListDioScreen(),
      ),
      const _MenuItem(
        '03',
        'MULTIPART UPLOAD',
        Icons.add_a_photo_rounded,
        'Perbarui foto profil',
        'Pilih foto dari kamera atau galeri, lalu unggah dengan indikator progres.',
        Color(0xFFD8794F),
        ProfileScreen(),
      ),
      const _MenuItem(
        '04',
        'HIVE + OFFLINE CACHE',
        Icons.offline_bolt,
        'Latihan 8.3',
        'Offline cache dengan Hive',
        Color(0xFF7A5BB5),
        OfflinePostListScreen(),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            _heroCard(),
            const SizedBox(height: 28),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MULAI BELAJAR',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Jelajahi latihan',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: const Color(0xFF202A27),
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '04 MODUL',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final item in menu) ...[
              _moduleCard(context, item),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 10),
            Center(
              child: Text(
                'DIBUAT UNTUK PRAKTIKUM PEMROGRAMAN MOBILE',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF143D35), Color(0xFF267462)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -54,
              right: -42,
              child: _heroOrb(190, Colors.white.withValues(alpha: 0.06)),
            ),
            Positioned(
              bottom: -96,
              right: 48,
              child: _heroOrb(
                  175, const Color(0xFFFFC58C).withValues(alpha: 0.12)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.auto_stories_rounded,
                          color: Color(0xFFFFC58C),
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Text(
                        'NEWS APP',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.14)),
                        ),
                        child: const Text(
                          'BAB 07-08',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Berita dan data,\nlebih dekat.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.08,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Jelajahi REST API dan cache offline lewat empat latihan.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      height: 1.45,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      _heroTag(Icons.public_rounded, 'REST API'),
                      const SizedBox(width: 9),
                      _heroTag(Icons.school_rounded, 'PRAKTIKUM'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroOrb(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  Widget _heroTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFFFFC58C)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _moduleCard(BuildContext context, _MenuItem item) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => item.page),
        ),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE7E9E4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(item.icon, color: item.color, size: 25),
                  ),
                  const Spacer(),
                  Text(
                    item.number,
                    style: textTheme.titleLarge?.copyWith(
                      color: item.color.withValues(alpha: 0.55),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                item.label,
                style: textTheme.labelSmall?.copyWith(
                  color: item.color,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                item.title,
                style: textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF202A27),
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.subtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'BUKA LATIHAN',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Icon(Icons.arrow_forward_rounded,
                      size: 16, color: scheme.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
