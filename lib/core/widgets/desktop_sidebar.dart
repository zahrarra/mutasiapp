// lib/core/widgets/desktop_sidebar.dart
//
// Sidebar desktop bersama untuk semua role MutasiKu — warna hijau-teal MutasiKu.
//
// Desktop (>= 960px, breakpoint yang sama dengan login_screen.dart dan
// profile_screen.dart): bottom nav disembunyikan (lihat
// CustomFloatingNavBar.scaffoldBottomBar) dan navigasi hanya lewat sidebar
// kiri ini. Di HP (< 960px) sidebar tidak tampil; bottom nav tetap dipakai.
//
// Gaya MutasiKu: lebar 270px, gradien hijau-teal #001A27 → #00273A → #06344D
// (sama seperti halaman login), teks putih, sisi kanan lurus tanpa sudut
// membulat (kotak), bayangan besar. Label seksi huruf kecil 10px bold
// uppercase tracking lebar warna putih 40%. Item: ikon 18px + label 12.5px,
// padding vertikal 8px horizontal 12px, rounded-xl. Item aktif: latar putih,
// teks teal gelap #06344D bold, bayangan kecil, chevron "▸" di kanan warna
// brand. Item tidak aktif: teks putih 90%, hover latar putih 10%. Badge
// jumlah (kuning amber) di item Notifikasi.
//
// Item menu TIDAK diduplikasi di sini — dipakai ulang dari
// RoleNavConfig.getNavItemsForRole(role) yang sama dengan bottom nav,
// supaya daftar item tidak drift. Logika item aktif juga sama dengan
// _isItemActive di CustomFloatingNavBar (termasuk alias-aliannya), dan tap
// item menavigasi sama (context.go; Audit Log admin pakai context.push).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/router/route_names.dart';
import '../../features/auth/domain/entities/user_role.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/notification/presentation/providers/notification_provider.dart';
import 'custom_floating_nav_bar.dart';

/// Warna sidebar — gradien hijau-teal MutasiKu (sama seperti halaman login).
abstract final class _SB {
  static const tealTop = Color(0xFF001A27);
  static const tealMid = Color(0xFF00273A);
  static const tealBottom = Color(0xFF06344D);
  static const brandDark = Color(0xFF06344D);
  static const amberBadgeBg = Color(0xFFFBBF24);
  static const amberBadgeText = Color(0xFF78350F);
  static const logoutText = Color(0xFFFCA5A5);
}

/// Sidebar desktop MutasiKu untuk satu [role].
///
/// Menampilkan logo asli MutasiKu + "MutasiKu" dan "PT. Bank Sulteng" di area
/// atas (72px), identitas pengguna
/// yang login, label seksi "MENU", item dari
/// [RoleNavConfig.getNavItemsForRole], dan item "Keluar" di bawah.
class DesktopSidebar extends ConsumerWidget {
  static const double width = 270;

  final UserRole role;
  final ValueChanged<CustomNavItem>? onItemTap;

  const DesktopSidebar({super.key, required this.role, this.onItemTap});

  String _getActiveRoute(BuildContext context) {
    try {
      return GoRouterState.of(context).matchedLocation;
    } catch (_) {
      return '';
    }
  }

  // Logika yang sama dengan _isItemActive di CustomFloatingNavBar,
  // termasuk alias-aliannya — sub-route detail tetap aktif di tab induk.
  bool _isItemActive(CustomNavItem item, String activeLocation) {
    if (activeLocation.isEmpty) return false;
    if (activeLocation == item.route) return true;

    // Alias Pemohon mutasi
    if (item.route == RouteNames.pemohonMutasiPath) {
      if (activeLocation == '/pemohon/mutations' ||
          activeLocation == '/pemohon/history' ||
          activeLocation == '/pemohon/mutation-history' ||
          activeLocation.startsWith('${RouteNames.pemohonMutasiPath}/')) {
        return true;
      }
    }

    // Admin Master Data alias (categories & locations)
    if (item.route == RouteNames.adminCategoriesPath) {
      if (activeLocation == RouteNames.adminCategoriesPath ||
          activeLocation == RouteNames.adminLocationsPath ||
          activeLocation == RouteNames.adminCriteriaPath) {
        return true;
      }
    }

    // Sub-route detail tetap aktif di tab induk (opsional)
    if (item.route != RouteNames.pemohonMutasiPath &&
        activeLocation.startsWith('${item.route}/')) {
      return true;
    }

    return false;
  }

  void _onTap(BuildContext context, CustomNavItem item, bool isActive) {
    if (onItemTap != null) {
      onItemTap!(item);
      return;
    }
    if (isActive) return;
    if (item.route == RouteNames.adminAuditLogPath) {
      context.push(item.route);
    } else {
      context.go(item.route);
    }
  }

  String _initials(String name) {
    final clean = name.trim();
    if (clean.isEmpty || clean == '-') return '?';
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.length >= 2
          ? parts.first.substring(0, 2).toUpperCase()
          : parts.first.toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _roleLabel(UserRole role) {
    switch (role) {
      case UserRole.pemohon:
        return 'Pemohon';
      case UserRole.operator:
        return 'Operator';
      case UserRole.bagianAset:
        return 'Bagian Aset';
      case UserRole.kadiv:
        return 'Pemimpin Divisi';
      case UserRole.admin:
        return 'Admin';
    }
  }

  /// Logout — pola yang sama dengan layar Profil: dialog konfirmasi
  /// "Keluar dari Akun?" dulu, lalu authStateProvider.logout() dan kembali
  /// ke halaman login.
  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0xFF0F172A).withValues(alpha: 0.6),
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFEF2F2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: Color(0xFFB42318),
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Keluar dari Akun?',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Apakah Anda yakin ingin keluar dari aplikasi MutasiKu?',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: const Color(0xFF52606D),
                      height: 1.4,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF52606D),
                            side: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            'Batal',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFB42318),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            'Ya, Keluar',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (ok == true && context.mounted) {
      await ref.read(authStateProvider.notifier).logout();
      if (context.mounted) {
        context.go(RouteNames.loginPath);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = RoleNavConfig.getNavItemsForRole(role);
    final user = ref.watch(authStateProvider).user;
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final activeLocation = _getActiveRoute(context);

    final name = user?.name ?? '-';
    final email = user?.email ?? user?.username ?? '';

    return Container(
      width: width,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_SB.tealTop, _SB.tealMid, _SB.tealBottom],
        ),
        // Kotak: sisi kanan lurus, tanpa sudut membulat.
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 24,
            offset: Offset(4, 0),
          ),
        ],
      ),
      child: SafeArea(
        right: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Area logo atas (72px): logo asli + "MutasiKu" ────────────
              SizedBox(
                height: 72,
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/icons/ikon_mutasiku.png',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MutasiKu',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'PT. Bank Sulteng',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.65),
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Identitas pengguna yang login ────────────────────────────
              if (user != null) ...[
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      child: Text(
                        _initials(name),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _roleLabel(role),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.6),
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 52),
                    child: Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        color: Colors.white.withValues(alpha: 0.5),
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],

              Divider(
                color: Colors.white.withValues(alpha: 0.12),
                height: 1,
              ),
              const SizedBox(height: 16),

              // ── Label seksi ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  'MENU',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.4),
                    letterSpacing: 1.5,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // ── Item menu ────────────────────────────────────────────────
              ...items.map((item) {
                final isActive = _isItemActive(item, activeLocation);
                final isNotif = item.label.toLowerCase() == 'notifikasi';
                final showBadge =
                    item.hasBadge ?? (isNotif && unreadCount > 0);

                final bg = isActive ? Colors.white : Colors.transparent;
                final fg = isActive
                    ? _SB.brandDark
                    : Colors.white.withValues(alpha: 0.9);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Material(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                    elevation: isActive ? 2 : 0,
                    shadowColor: Colors.black.withValues(alpha: 0.2),
                    child: InkWell(
                      onTap: () => _onTap(context, item, isActive),
                      hoverColor: isActive
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Icon(item.icon, size: 18, color: fg),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: isActive
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: fg,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                            if (showBadge) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _SB.amberBadgeBg,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  unreadCount > 99
                                      ? '99+'
                                      : '$unreadCount',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: _SB.amberBadgeText,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ),
                            ],
                            if (isActive) ...[
                              const SizedBox(width: 8),
                              Text(
                                '▸',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: _SB.brandDark,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),

              const Spacer(),

              // ── Keluar ───────────────────────────────────────────────────
              Divider(
                color: Colors.white.withValues(alpha: 0.12),
                height: 1,
              ),
              const SizedBox(height: 8),
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => _confirmLogout(context, ref),
                  hoverColor: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.logout_rounded,
                          size: 18,
                          color: _SB.logoutText,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Keluar',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: _SB.logoutText,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pembungkus layar: di desktop (>= 960px) menampilkan [DesktopSidebar] di
/// kiri dan [child] di kanan (Row: sidebar 270px + konten Expanded); di HP
/// (< 960px) hanya menampilkan [child] apa adanya (bottom nav tetap
/// dipakai, lihat CustomFloatingNavBar.scaffoldBottomBar).
///
/// Pakai: bungkus Scaffold layar yang memakai bottom nav:
/// ```dart
/// return DesktopSidebarScaffold(
///   role: UserRole.pemohon,
///   child: Scaffold(..., bottomNavigationBar: ...),
/// );
/// ```
/// Jika [role] null, sidebar tidak ditampilkan (child saja).
class DesktopSidebarScaffold extends StatelessWidget {
  static const double desktopBreakpoint = 960;

  final UserRole? role;
  final Widget child;
  final ValueChanged<CustomNavItem>? onItemTap;

  const DesktopSidebarScaffold({
    super.key,
    required this.role,
    required this.child,
    this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= desktopBreakpoint;
        if (!isDesktop || role == null) return child;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DesktopSidebar(role: role!, onItemTap: onItemTap),
            Expanded(child: child),
          ],
        );
      },
    );
  }
}
