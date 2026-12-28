import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../core/constants.dart';
import '../core/link_utils.dart';
import '../core/storage.dart';
import '../routes.dart';
import '../services/api_client.dart';
import '../widgets/common.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  bool _loading = false;

  // Mode "Hubungi Admin" (aktif saat AppEnv.enablePasswordResetOtp == false)
  final _accountHint = TextEditingController();
  bool _loadingContacts = false;
  String? _contactsError;
  List<Map<String, dynamic>> _contacts = const [];
  static const _kContactsCacheKey = 'public_contacts_v1';

  @override
  void initState() {
    super.initState();
    if (!AppEnv.enablePasswordResetOtp) {
      _loadAdminContacts();
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _accountHint.dispose();
    super.dispose();
  }

  Future<void> _loadAdminContacts() async {
    setState(() {
      _loadingContacts = true;
      _contactsError = null;
    });
    try {
      final rawList = await ApiClient().getContacts();
      await Prefs.setCachedJson(_kContactsCacheKey, rawList);
      final visible = rawList
          .whereType<Map>()
          .where((m) => m['visible'] != false)
          .map((m) => m.cast<String, dynamic>())
          .toList();
      if (!mounted) return;
      setState(() {
        _contacts = visible;
        _loadingContacts = false;
      });
    } catch (e) {
      if (e is ApiError && e.status == 0) {
        final cached = await Prefs.getCachedJson(_kContactsCacheKey);
        if (cached is List) {
          final visible = cached
              .whereType<Map>()
              .where((m) => m['visible'] != false)
              .map((m) => m.cast<String, dynamic>())
              .toList();
          if (!mounted) return;
          setState(() {
            _contacts = visible;
            _loadingContacts = false;
          });
          showAppSnackBar(
            context,
            message: 'Menampilkan kontak tersimpan (mode luring).',
          );
          return;
        }
        if (!mounted) return;
        setState(() {
          _contacts = const [];
          _contactsError = 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
          _loadingContacts = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _contacts = const [];
          _contactsError = 'Gagal memuat kontak Admin. Silakan coba lagi.';
          _loadingContacts = false;
        });
      }
    }
  }

  Future<void> _contactAdminViaWa(String? rawPhone, {String? adminName}) async {
    final cleanName = (adminName ?? '').trim();
    final targetName = cleanName.isNotEmpty ? ' $cleanName' : ' Admin ENI Care';
    final hint = _accountHint.text.trim();
    final msg = hint.isNotEmpty
        ? 'Halo$targetName, saya lupa kata sandi akun ENI Care saya (Akun: $hint). Mohon bantuannya untuk pengaturan ulang kata sandi.'
        : 'Halo$targetName, saya lupa kata sandi akun ENI Care saya. Mohon bantuannya untuk pengaturan ulang kata sandi.';
    final ok = await launchWhatsAppWithFallback(
      context,
      rawPhone,
      text: msg,
      viewerTitle: 'WhatsApp Admin',
    );
    if (!ok && mounted) {
      await showAppInfoDialog(
        context,
        title: 'Error',
        message: 'Nomor WhatsApp Admin tidak tersedia.',
        isError: true,
      );
    }
  }

  String? _validatePhone(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Nomor WhatsApp wajib diisi';
    if (s.replaceAll(RegExp(r'\D'), '').length < 8) return 'Minimal 8 digit';
    return null;
  }

  Future<void> _requestOtp() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _loading = true);
    final phone = _phone.text.trim();

    try {
      await ApiClient().requestPasswordResetOtpWa(phone: phone);
      if (!mounted) return;

      await showAppInfoDialog(
        context,
        title: 'OTP Terkirim',
        message: 'Kode OTP telah dikirim ke WhatsApp Anda. Jika belum masuk dalam 1 menit, coba kirim ulang atau silakan hubungi Admin.',
      );

      if (!mounted) return;
      Navigator.pushNamed(
        context,
        Routes.reset,
        arguments: {'presetPhone': phone},
      );
    } catch (e) {
      if (!mounted) return;
      if (e is ApiError && e.status == 0) {
        showAppInfoDialog(
          context,
          title: 'Gagal Kirim',
          message: 'Tidak ada koneksi internet. Mohon periksa jaringan Anda atau silakan hubungi Admin.',
          isError: true,
        );
      } else {
        showAppInfoDialog(
          context,
          title: 'Gagal',
          message: '$e — coba beberapa saat lagi atau silakan hubungi Admin.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildContactAdminCard() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: AppLogo(size: 84)),
        const SizedBox(height: 18),
        const Text(
          'Lupa Kata Sandi?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Pengaturan ulang kata sandi saat ini dibantu langsung oleh Admin ENI Care agar keamanan akun tetap terjaga.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            color: Color(0xFF475569),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F9FF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFBAE6FD)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.support_agent_rounded, color: Color(0xFF0284C7), size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Hubungi Admin melalui WhatsApp di bawah ini dan sebutkan nama serta email atau nomor WhatsApp yang terdaftar pada akun Anda.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: Color(0xFF0C4A6E),
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Email atau Nama Akun (Opsional)',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _accountHint,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(fontFamily: 'Inter', fontSize: 14, color: Color(0xFF0F172A)),
          decoration: InputDecoration(
            hintText: 'Contoh: nama@email.com',
            hintStyle: const TextStyle(fontFamily: 'Inter', color: Color(0xFF94A3B8), fontSize: 14),
            prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF475569), size: 20),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.8),
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (_loadingContacts)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFF10B981)),
            ),
          )
        else if (_contacts.isNotEmpty)
          ..._contacts.map((c) {
            final name = (c['name'] ?? 'Admin ENI Care').toString().trim();
            final role = (c['role'] ?? '').toString().trim();
            final phone = (c['phone'] ?? '').toString().trim();
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    name.isNotEmpty ? name : 'Admin ENI Care',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  if (role.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      role,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        textStyle: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => _contactAdminViaWa(phone, adminName: name),
                      icon: const Icon(Icons.chat_rounded, size: 18),
                      label: const Text('Hubungi via WhatsApp', textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ),
            );
          })
        else ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(
              _contactsError ?? 'Daftar kontak Admin belum tersedia saat ini.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.5,
                color: Color(0xFF475569),
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: _loadAdminContacts,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text(
                'Muat Ulang Kontak',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0F172A),
                side: const BorderSide(color: Color(0xFFCBD5E1)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.pushNamed(context, Routes.contactResearchers),
              icon: const Icon(Icons.people_outline_rounded, size: 18),
              label: const Text(
                'Buka Halaman Kontak Peneliti',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF475569),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text(
              'Kembali ke Halaman Masuk',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpCard() {
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AppLogo(size: 90)),
          const SizedBox(height: 20),
          const Text(
            'Lupa Kata Sandi?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Masukkan nomor WhatsApp yang terdaftar untuk menerima kode OTP, atau silakan hubungi Admin.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF475569),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Nomor Ponsel (WhatsApp)',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            validator: _validatePhone,
            style: const TextStyle(fontFamily: 'Inter', fontSize: 15, color: Color(0xFF0F172A)),
            decoration: InputDecoration(
              hintText: 'Masukkan nomor WhatsApp',
              hintStyle: const TextStyle(fontFamily: 'Inter', color: Color(0xFF94A3B8), fontSize: 14),
              prefixIcon: const Icon(Icons.phone_android_rounded, color: Color(0xFF475569), size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF10B981), width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFEF4444)),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
              ),
              errorStyle: const TextStyle(
                fontFamily: 'Inter',
                color: Color(0xFFEF4444),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 28),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                disabledBackgroundColor: const Color(0xFFCBD5E1),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: _loading ? null : _requestOtp,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Kirim OTP', textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kLightSystemUiOverlayStyle,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          systemOverlayStyle: kLightSystemUiOverlayStyle,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A), size: 24),
            tooltip: 'Kembali',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F0F172A),
                        blurRadius: 16,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: AppEnv.enablePasswordResetOtp
                      ? _buildOtpCard()
                      : _buildContactAdminCard(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
