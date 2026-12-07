// lib/features/auth/presentation/screens/login_screen.dart
//
// Layar: Halaman Login (Responsif Desktop & Ponsel).
// Baseline: Stitch "MutasiKu — Portal Login & Tata Kelola Aset (Executive Redesign)"
// Screen ID: 658aa4d233d54aa78204fa309fcdca96
//
// Arsitektur UI:
// - Desktop / Laptop (>= 960px):
//   * Split-screen v2 sesuai mockup login MutasiKu v2: latar gradien navy gelap penuh layar.
//   * Kiri (42%): Kartu login putih membulat + bayangan — mini-brand logo "M" + MutasiKu,
//     judul "Masuk ke Akun", field Username & Password, Remember Me + Forgot Password?,
//     tombol Login gradien biru, catatan "Hubungi Administrator".
//   * Kanan (58%): Panel hero — tag "DIVISI UMUM DAN ASET · PT BANK SULTENG",
//     headline 3 baris "Lacak Mutasi Asetmu / dari Pengajuan / sampai Selesai.",
//     deskripsi singkat, 3 langkah vertikal bernomor, footer © 2026 PT Bank Sulteng.
//   * Font seluruh halaman login: Plus Jakarta Sans (sama seperti portal).
// - Ponsel / Tablet (< 960px):
//   * Tata letak satu kolom responsif yang mempertahankan gaya visual yang persis.
//   * Input yang rapi, fleksibel, ramah sentuhan, tanpa overflow, tanpa pergeseran horizontal.
// - Mempertahankan 100% logika autentikasi, manajemen state, validasi, perutean, dan test key.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/validators/form_validators.dart';
import '../providers/auth_provider.dart';

/// Token desain sesuai baseline Stitch Halaman Login (Executive Redesign)
abstract final class _LoginTheme {
  // Palet Warna Brand & Biru Dongker
  static const Color navy900 = Color(0xFF001A27);
  static const Color navy850 = Color(0xFF00273A);
  static const Color navy800 = Color(0xFF06344D);
  static const Color brandNavy = Color(0xFF13384D); // Tombol CTA Utama

  // Gradien & aksen split-screen desktop (mockup login MutasiKu)
  static const Color splitNavyStart = Color(0xFF0B2545);
  static const Color splitNavyMid = Color(0xFF13315C);
  static const Color splitNavyEnd = Color(0xFF1D4E89);
  static const Color splitAccent = Color(0xFF7FB3E8);
  static const Color splitButtonBlue = Color(0xFF2E7CC7);

  // Gradien v2 (mockup login MutasiKu v2)
  static const Color splitV2Deep = Color(0xFF10233F);
  static const Color splitV2End = Color(0xFF143A6B);

  // Palet Warna Teal & Cyan
  static const Color teal = Color(0xFF0F766E);
  static const Color teal400 = Color(0xFF2DD4BF);
  static const Color teal500 = Color(0xFF14B8A6);
  static const Color teal600 = Color(0xFF0D9488);

  // Permukaan & Latar Belakang
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);

  // Tipografi
  static const Color textHeading = Color(0xFF0F172A);
  static const Color textBody = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textPlaceholder = Color(0xFF94A3B8);

  // Status & Lencana
  static const Color error = Color(0xFFB42318);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color successGreen = Color(0xFF047857);
  static const Color successGreenBg = Color(0xFFECFDF5);
  static const Color successGreenBorder = Color(0xFFD1FAE5);

  static const Color trustGreen = Color(0xFF059669);
  static const Color trustGreenBorder = Color(0xFFA7F3D0);
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _remember = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref
        .read(authStateProvider.notifier)
        .login(_usernameController.text.trim(), _passwordController.text);
  }

  void _showHelpdeskDialog() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDFA),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCCFBF1)),
                    ),
                    child: const Icon(
                      Icons.help_outline_rounded,
                      color: _LoginTheme.teal,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Bantuan Akses MutasiKu',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _LoginTheme.textHeading,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Akun MutasiKu terintegrasi dengan kredensial Single Sign-On (SSO) pegawai internal.\n\nJika mengalami kendala masuk, pembaruan kata sandi, atau mutasi divisi tugas, silakan hubungi Helpdesk TI di ext. 1404 atau melalui portal dukungan internal.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  height: 1.5,
                  color: _LoginTheme.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _LoginTheme.brandNavy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Mengerti',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    final loading = auth.isLoading;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Batas resolusi (breakpoint): Ponsel / Tablet potret (< 960px)
        // Desktop / Laptop (>= 960px): Split-screen sesuai mockup login MutasiKu
        final isMobile = constraints.maxWidth < 960;
        if (isMobile) {
          return _buildMobileLayout(loading, auth, constraints);
        } else {
          return _buildDesktopLayout(loading, auth, constraints);
        }
      },
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // TATA LETAK PONSEL (< 960px): KANVAS FORMULIR SATU KOLOM RESPONSIF
  // ──────────────────────────────────────────────────────────────────────────
  Widget _buildMobileLayout(
    bool loading,
    dynamic auth,
    BoxConstraints constraints,
  ) {
    final horizontalPadding = math
        .max(20.0, math.min(28.0, constraints.maxWidth * 0.06))
        .toDouble();

    return Scaffold(
      backgroundColor: _LoginTheme.backgroundLight,
      body: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Lengkungan latar belakang ambien (lapisan melingkar persis sesuai gambar referensi)
          Positioned(
            top: -160,
            right: -160,
            child: IgnorePointer(
              child: Container(
                width: 480,
                height: 480,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE8F1F7).withValues(alpha: 0.65),
                ),
              ),
            ),
          ),
          Positioned(
            top: -80,
            right: -80,
            child: IgnorePointer(
              child: Container(
                width: 360,
                height: 360,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFDFEBF4).withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
          Positioned(
            top: 60,
            right: 10,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFD6E5F1).withValues(alpha: 0.40),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    16,
                    horizontalPadding,
                    24,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Bilah Atas: Tombol Kembali & Lencana Internal MutasiKu
                        _buildTopHeader(),

                        const SizedBox(height: 32),

                        // Bagian Judul: Selamat Datang!
                        _buildHeadingSection(),

                        const SizedBox(height: 24),

                        // Banner Peringatan Kesalahan (jika autentikasi gagal)
                        if (auth.failure != null) ...[
                          _buildErrorBanner(
                            _resolveLoginErrorMessage(auth.failure!),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Input 1: Kartu Input Alamat Email / NIP
                        _buildUsernameField(),

                        const SizedBox(height: 14),

                        // Input 2: Kartu Input Kata Sandi
                        _buildPasswordField(),

                        const SizedBox(height: 14),

                        // Baris Utilitas: Ingat Saya & Lupa Kata Sandi
                        _buildUtilityRow(),

                        const SizedBox(height: 18),

                        // CTA Utama: Tombol Masuk Bertingkat
                        _buildSubmitButton(loading),

                        const SizedBox(height: 20),

                        // Kartu Kepercayaan & Keamanan Perusahaan
                        _buildEnterpriseTrustCard(),

                        const SizedBox(height: 18),

                        // Tautan Helpdesk
                        _buildHelpdeskLink(),

                        const SizedBox(height: 36),

                        // Footer Bawah
                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }  // ──────────────────────────────────────────────────────────────────────────
  //
  // TATA LETAK DESKTOP (>= 960px): SPLIT-SCREEN SESUAI MOCKUP LOGIN MUTASIKU
  //
  // ──────────────────────────────────────────────────────────────────────────

  Widget _buildDesktopLayout(
    bool loading,
    dynamic auth,
    BoxConstraints constraints,
  ) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              _LoginTheme.splitV2Deep,
              _LoginTheme.splitNavyStart,
              _LoginTheme.splitV2End,
            ],
            stops: const [0.0, 0.55, 1.0],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Hiasan lingkaran halus transparan di latar gradien.
            Positioned(
              top: -100,
              left: -100,
              child: IgnorePointer(
                child: Container(
                  width: 360,
                  height: 360,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _LoginTheme.splitAccent.withValues(alpha: 0.16),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -180,
              right: -120,
              child: IgnorePointer(
                child: Container(
                  width: 420,
                  height: 420,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                // ── Kolom Kiri (42%): Kartu login putih ──
                Expanded(
                  flex: 42,
                  child: LayoutBuilder(
                    builder: (context, rightConstraints) {
                      final cardWidth = math.min(
                        400.0,
                        rightConstraints.maxWidth - 48,
                      );
                      return Center(
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 24,
                          ),
                          child: SizedBox(
                            width: cardWidth,
                            child: _buildDesktopLoginCard(loading, auth),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // ── Kolom Kanan (58%): Panel hero brand ──
                Expanded(flex: 58, child: _buildDesktopHeroPanel()),
              ],
            ),
          ],
        ),
      ),
    );
  }


  // ──────────────────────────────────────────────────────────────────────────
  //
  // PANEL HERO DESKTOP (Kolom Kiri 55% — Split-Screen Mockup Login MutasiKu)
  //
  // ──────────────────────────────────────────────────────────────────────────

  Widget _buildDesktopHeroPanel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 48, 64, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tag divisi.
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _LoginTheme.splitAccent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _LoginTheme.splitAccent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      'DIVISI UMUM DAN ASET \u00b7 PT BANK SULTENG',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFBCD8F5),
                        letterSpacing: 1,
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Headline 3 baris.
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Lacak Mutasi Asetmu\ndari Pengajuan\n',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.18,
                            letterSpacing: -0.5,
                          ),
                        ),
                        TextSpan(
                          text: 'sampai Selesai.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            color: _LoginTheme.splitAccent,
                            height: 1.18,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(
                      'Satu aplikasi untuk mengajukan dan memantau mutasi aset. Setiap tahap tercatat dan bisa kamu lihat statusnya.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFFD7E5F4),
                        height: 1.65,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // 3 langkah vertikal bernomor.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      children: [
                        _buildDesktopStep(
                          number: '1',
                          title: 'Pemohon mengajukan mutasi',
                          desc: 'Pilih aset, lokasi tujuan, lampirkan SK SDM, lalu ajukan.',
                        ),
                        _buildDesktopStep(
                          number: '2',
                          title: 'Operator & Bagian Aset memverifikasi',
                          desc: 'Kelengkapan berkas diperiksa, lalu data aset diverifikasi.',
                        ),
                        _buildDesktopStep(
                          number: '3',
                          title: 'Kadiv menyetujui, pemohon konfirmasi',
                          desc: 'Setelah disetujui, pemohon konfirmasi penerimaan aset dan selesai.',
                          isLast: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Footer panel kanan.
          Text(
            '\u00a9 2026 PT Bank Sulteng \u2014 Divisi Umum dan Aset',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF9DB8D4),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildBrandEmblem({required double size, required double radius}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF002233),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: _LoginTheme.teal400.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _LoginTheme.teal400.withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.72, size * 0.72),
          painter: const _MutasiKuEmblemRibbonPainter(),
        ),
      ),
    );
  }

  Widget _buildDesktopStep({
    required String number,
    required String title,
    required String desc,
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          top: const BorderSide(color: Color(0x24FFFFFF)),
          bottom: isLast
              ? const BorderSide(color: Color(0x24FFFFFF))
              : BorderSide.none,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: _LoginTheme.splitButtonBlue,
            ),
            child: Center(
              child: Text(
                number,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFC9D9EC),
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  //
  // KARTU LOGIN DESKTOP (Kolom Kanan 45% — Kartu Putih Split-Screen)
  //
  // ──────────────────────────────────────────────────────────────────────────

  Widget _buildDesktopLoginCard(bool loading, dynamic auth) {
    return Container(
      padding: const EdgeInsets.fromLTRB(36, 38, 36, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 60,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Mini-brand: logo "M" + MutasiKu.
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _LoginTheme.splitButtonBlue,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Center(
                    child: Text(
                      'M',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'MutasiKu',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF10233F),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Text(
              'Masuk ke Akun',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF10233F),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Silakan masukkan username dan kata sandi Anda',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF6B7A90),
              ),
            ),
            const SizedBox(height: 26),
            // Banner Peringatan Kesalahan (jika autentikasi gagal)
            if (auth.failure != null) ...[
              _buildErrorBanner(
                _resolveLoginErrorMessage(auth.failure!),
              ),
              const SizedBox(height: 16),
            ],
            _buildDesktopFieldLabel('Username'),
            const SizedBox(height: 7),
            _buildUsernameField(),
            const SizedBox(height: 16),
            _buildDesktopFieldLabel('Password'),
            const SizedBox(height: 7),
            _buildPasswordField(),
            const SizedBox(height: 16),
            // Baris Utilitas: Remember Me & Forgot Password?
            _buildDesktopUtilityRow(),
            const SizedBox(height: 22),
            // CTA Utama: Tombol Login gradien biru
            _buildDesktopSubmitButton(loading),
            const SizedBox(height: 22),
            Center(
              child: InkWell(
                onTap: _showHelpdeskDialog,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Kendala akses atau belum punya akun? ',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF7A8A9E),
                            height: 1.6,
                          ),
                        ),
                        TextSpan(
                          text: 'Hubungi Administrator',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: _LoginTheme.splitButtonBlue,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF2B3A4F),
      ),
    );
  }

  Widget _buildDesktopUtilityRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Remember Me
        InkWell(
          onTap: () => setState(() => _remember = !_remember),
          borderRadius: BorderRadius.circular(6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: Checkbox(
                  value: _remember,
                  activeColor: _LoginTheme.splitButtonBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  side: const BorderSide(
                    color: Color(0xFFCBD5E1),
                    width: 1.5,
                  ),
                  onChanged: (v) => setState(() => _remember = v ?? false),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                'Remember Me',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF4A5A70),
                ),
              ),
            ],
          ),
        ),
        // Forgot Password?
        GestureDetector(
          onTap: _showHelpdeskDialog,
          child: Text(
            'Forgot Password?',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _LoginTheme.splitButtonBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopSubmitButton(bool loading) {
    return SizedBox(
      height: 50,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('login_submit_button'),
          onTap: loading ? null : _login,
          borderRadius: BorderRadius.circular(10),
          child: Ink(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  _LoginTheme.splitNavyEnd,
                  _LoginTheme.splitButtonBlue,
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: loading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Sedang masuk...',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      'Login',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }



  // ──────────────────────────────────────────────────────────────────────────
  // KOMPONEN FORMULIR BERSAMA
  // ──────────────────────────────────────────────────────────────────────────
  Widget _buildTopHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Tombol Kembali
        InkWell(
          onTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(RouteNames.landingPath);
            }
          },
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: _LoginTheme.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back,
              color: Color(0xFF334155),
              size: 20,
            ),
          ),
        ),

        // Pil Indikator Status: Emblem Logo + MutasiKu + Internal
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: _LoginTheme.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildBrandEmblem(size: 22, radius: 6),
              const SizedBox(width: 8),
              Text(
                'MutasiKu',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _LoginTheme.successGreenBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: _LoginTheme.successGreenBorder),
                ),
                child: Text(
                  'Internal',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _LoginTheme.successGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeadingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selamat Datang!',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: _LoginTheme.textHeading,
            letterSpacing: -0.6,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Kelola pengajuan mutasi aset\ndengan mudah.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: _LoginTheme.textMuted,
            height: 1.35,
          ),
        ),
      ],
    );
  }

  String _resolveLoginErrorMessage(Failure failure) {
    if (failure is NetworkFailure) {
      final msg = failure.message?.toLowerCase() ?? '';
      if (msg.contains('timeout')) {
        return 'Waktu permintaan habis. Silakan periksa koneksi Anda dan coba lagi.';
      }
      return 'Koneksi ke server tidak tersedia. Periksa koneksi Anda, lalu coba lagi.';
    }
    if (failure is UnauthorizedFailure) {
      final raw = (failure.message ?? '').trim();
      final lower = raw.toLowerCase();
      if (lower.contains('dinonaktifkan') ||
          lower.contains('tidak aktif') ||
          lower.contains('inactive')) {
        return raw.isNotEmpty
            ? raw
            : 'Akun Anda telah dinonaktifkan oleh Administrator. Silakan hubungi Admin.';
      }
      return 'Email atau kata sandi salah.';
    }
    if (failure is ForbiddenFailure) {
      final raw = (failure.message ?? '').trim();
      if (raw.isNotEmpty &&
          !raw.contains('403') &&
          !raw.toLowerCase().contains('forbidden')) {
        return raw;
      }
      return 'Akun Anda telah dinonaktifkan oleh Administrator. Silakan hubungi Admin.';
    }
    if (failure is ServerFailure) {
      return 'Terjadi kesalahan pada server. Silakan coba lagi.';
    }
    if (failure is ValidationFailure) {
      return failure.message ??
          'Format alamat email atau kata sandi tidak valid.';
    }
    return failure.userMessage;
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _LoginTheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _LoginTheme.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: _LoginTheme.error,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.plusJakartaSans(
                color: _LoginTheme.error,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsernameField() {
    return Container(
      decoration: BoxDecoration(
        color: _LoginTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _LoginTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextFormField(
        key: const Key('login_username_field'),
        controller: _usernameController,
        textInputAction: TextInputAction.next,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
          color: _LoginTheme.textBody,
        ),
        decoration: InputDecoration(
          hintText: 'Email',
          hintStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            color: _LoginTheme.textPlaceholder,
          ),
          prefixIcon: const Icon(
            Icons.person_outline_rounded,
            size: 19,
            color: _LoginTheme.textPlaceholder,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        validator: FormValidators.email,
      ),
    );
  }

  Widget _buildPasswordField() {
    return Container(
      decoration: BoxDecoration(
        color: _LoginTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _LoginTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextFormField(
        key: const Key('login_password_field'),
        controller: _passwordController,
        obscureText: _obscure,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _login(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
          color: _LoginTheme.textBody,
        ),
        decoration: InputDecoration(
          hintText: 'Kata Sandi',
          hintStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            color: _LoginTheme.textPlaceholder,
          ),
          prefixIcon: const Icon(
            Icons.lock_outline_rounded,
            size: 19,
            color: _LoginTheme.textPlaceholder,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 19,
              color: _LoginTheme.textPlaceholder,
            ),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Kata sandi wajib diisi' : null,
      ),
    );
  }

  Widget _buildUtilityRow() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        // Ingat Saya
        InkWell(
          onTap: () => setState(() => _remember = !_remember),
          borderRadius: BorderRadius.circular(6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: Checkbox(
                  value: _remember,
                  activeColor: _LoginTheme.brandNavy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
                  onChanged: (v) => setState(() => _remember = v ?? false),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Ingat saya',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: _LoginTheme.textMuted,
                ),
              ),
            ],
          ),
        ),

        // Lupa Kata Sandi
        GestureDetector(
          onTap: _showHelpdeskDialog,
          child: Text(
            'Lupa kata sandi?',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(bool loading) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        key: const Key('login_submit_button'),
        onPressed: loading ? null : _login,
        style: ElevatedButton.styleFrom(
          backgroundColor: _LoginTheme.brandNavy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _LoginTheme.brandNavy.withValues(alpha: 0.7),
          elevation: 1,
          shadowColor: Colors.black.withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Sedang masuk...',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              )
            : Text(
                'Masuk',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
      ),
    );
  }

  Widget _buildEnterpriseTrustCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FBFE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCECF5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _LoginTheme.successGreenBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _LoginTheme.trustGreenBorder),
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: _LoginTheme.trustGreen,
              size: 18,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sistem Terotentikasi & Terproteksi',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Akses hanya diperuntukkan bagi pegawai resmi. Setiap aktivitas pencatatan mutasi aset diawasi oleh audit log SIPA.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: _LoginTheme.textMuted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpdeskLink() {
    return Center(
      child: InkWell(
        onTap: _showHelpdeskDialog,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.help_outline_rounded,
                size: 15,
                color: _LoginTheme.textPlaceholder,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Butuh bantuan akses? ',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: _LoginTheme.textMuted,
                        ),
                      ),
                      TextSpan(
                        text: 'Hubungi Helpdesk TI',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock_rounded,
              size: 12,
              color: _LoginTheme.textPlaceholder,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Sistem Pengelolaan Mutasi & Inventaris Aset',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: _LoginTheme.textMuted,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'MutasiKu v1.1.0 • Divisi Umum & Aset',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            color: _LoginTheme.textPlaceholder,
          ),
        ),
      ],
    );
  }
}

/// CustomPainter untuk Dynamic S / Ikon Pita Pertukaran Ganda
class _MutasiKuEmblemRibbonPainter extends CustomPainter {
  const _MutasiKuEmblemRibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 120.0;
    canvas.save();
    canvas.scale(scale, scale);

    // 1. Kapsul / pita atas mengarah ke kanan (Putih)
    final topPath = Path()
      ..moveTo(38, 42)
      ..cubicTo(38, 35.37, 43.37, 30, 50, 30)
      ..lineTo(70, 30)
      ..cubicTo(76.63, 30, 82, 35.37, 82, 42)
      ..cubicTo(82, 48.63, 76.63, 54, 70, 54)
      ..lineTo(54, 54)
      ..cubicTo(47.37, 54, 42, 59.37, 42, 66);

    final topPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(topPath, topPaint);

    // 2. Kapsul / pita bawah mengarah ke kiri (Gradien Aksen: Cyan ke Teal)
    final bottomPath = Path()
      ..moveTo(82, 54)
      ..cubicTo(82, 60.63, 76.63, 66, 70, 66)
      ..lineTo(50, 66)
      ..cubicTo(43.37, 66, 38, 71.37, 38, 78)
      ..cubicTo(38, 84.63, 43.37, 90, 50, 90)
      ..lineTo(70, 90)
      ..cubicTo(76.63, 90, 82, 84.63, 82, 78);

    final bottomPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Color(0xFF0284C7), Color(0xFF14B8A6)],
      ).createShader(const Rect.fromLTWH(38, 54, 44, 36))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(bottomPath, bottomPaint);

    // 3. Penanda aksen panah penunjuk arah pada alur perpindahan
    final topArrow = Path()
      ..moveTo(76, 26)
      ..lineTo(84, 30)
      ..lineTo(76, 34)
      ..close();
    canvas.drawPath(
      topArrow,
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.fill,
    );

    final bottomArrow = Path()
      ..moveTo(44, 86)
      ..lineTo(36, 90)
      ..lineTo(44, 94)
      ..close();
    canvas.drawPath(
      bottomArrow,
      Paint()
        ..color = const Color(0xFF2DD4BF)
        ..style = PaintingStyle.fill,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
