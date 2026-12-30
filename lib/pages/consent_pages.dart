import 'package:material_ui/material_ui.dart';
import '../core/constants.dart';
import '../core/storage.dart';
import '../routes.dart';
import '../services/api_client.dart';
import '../widgets/common.dart';

String _formatDate(String? isoString) {
  if (isoString == null || isoString.isEmpty) return kConsentLastUpdated;
  try {
    final dt = DateTime.parse(isoString).toLocal();
    final y = dt.year;
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  } catch (_) {
    return kConsentLastUpdated;
  }
}

// Read Only Page
class ConsentReadOnlyPage extends StatefulWidget {
  const ConsentReadOnlyPage({super.key});
  @override
  State<ConsentReadOnlyPage> createState() => _ConsentReadOnlyPageState();
}

class _ConsentReadOnlyPageState extends State<ConsentReadOnlyPage> {
  String _text = '';
  String _date = kConsentLastUpdated;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final api = ApiClient();
    try {
      final data = await api.getConsentData();
      if (mounted) {
        setState(() {
          if (data['text'] != null && data['text'].toString().isNotEmpty) {
            _text = data['text'];
            _date = _formatDate(data['updatedAt']);
          } else {
            _text = _defaultConsentText;
          }
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _text = _defaultConsentText;
          _loading = false;
        });

        if (e is ApiError && e.status == 0) {
          showAppSnackBar(
            context,
            message: 'Offline: Menampilkan teks standar.',
            backgroundColor: const Color(0xFF0F172A),
            icon: Icons.info_outline,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Informed Consent',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF10B981),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x08000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _ConsentHeader(date: _date),
                          const Divider(height: 1, color: Color(0xFFE2E8F0)),
                          Expanded(child: _ConsentText(text: _text)),
                        ],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF475569),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Kembali'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// Register Flow Version
class ConsentRegisterPage extends StatefulWidget {
  const ConsentRegisterPage({super.key});

  @override
  State<ConsentRegisterPage> createState() => _ConsentRegisterPageState();
}

class _ConsentRegisterPageState extends State<ConsentRegisterPage> {
  final _scroll = ScrollController();
  bool _atBottom = false;
  bool _submitting = false;
  bool _loadingContent = true;
  String _contentBody = '';
  String _contentDate = kConsentLastUpdated;
  Map<String, dynamic>? _payload;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadContent();
  }

  Future<void> _showPendingAdminDialog({
    required String title,
    required String message,
  }) async {
    if (!mounted) return;
    final goLogin = await showAppActionDialog(
      context,
      title: title,
      message: message,
      variant: InfoDialogVariant.warning,
      icon: Icons.hourglass_top_rounded,
      primaryLabel: 'Kembali ke Masuk',
      secondaryLabel: 'Baca Materi (Mode Tamu)',
      barrierDismissible: false,
      canPop: false,
    );
    if (!mounted) return;
    if (goLogin == false) {
      await Prefs.clearAll();
      await Prefs.setRole('guest');
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, Routes.patientShell, (_) => false);
    } else {
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
    }
  }

  // Helper Alert Dialog
  Future<void> _showDialogInfo(String title, String message, {bool isError = false}) {
    return showAppInfoDialog(
      context,
      title: title,
      message: message,
      isError: isError,
    );
  }

  Future<void> _loadContent() async {
    final api = ApiClient();
    try {
      final data = await api.getConsentData();
      if (mounted) {
        setState(() {
          if (data['text'] != null && data['text'].toString().isNotEmpty) {
            _contentBody = data['text'];
            _contentDate = _formatDate(data['updatedAt']);
          } else {
            _contentBody = _defaultConsentText;
          }
          _loadingContent = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _contentBody = _defaultConsentText;
          _loadingContent = false;
        });
        if (e is ApiError && e.status == 0) {
          showAppSnackBar(
            context,
            message: 'Offline: Menampilkan teks standar.',
            backgroundColor: const Color(0xFF0F172A),
            icon: Icons.info_outline,
          );
        }
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    Map<String, dynamic>? p;
    if (args is Map) {
      final m = args.cast<String, dynamic>();
      final inner = m['payload'];
      if (inner is Map) p = inner.cast<String, dynamic>();
    }
    _payload = p;
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    final nowAtBottom = pos.pixels >= pos.maxScrollExtent && pos.maxScrollExtent > 0;
    if (nowAtBottom != _atBottom) {
      setState(() => _atBottom = nowAtBottom);
    }
  }

  Future<void> _agreeAndRegister() async {
    if (_payload == null) {
      _showDialogInfo("Error", "Data pendaftaran tidak ditemukan. Silakan ulangi.", isError: true);
      return;
    }
    if (!_atBottom) {
      _showDialogInfo("Baca Dahulu", "Silakan scroll sampai bawah untuk menyetujui.", isError: true);
      return;
    }

    final name = (_payload!['name'] as String? ?? '').trim();
    final email = (_payload!['email'] as String? ?? '').trim();
    final phone = (_payload!['phone'] as String? ?? '').replaceAll(RegExp(r'\D'), '');
    final password = (_payload!['password'] as String? ?? '');
    final role = (_payload!['role'] as String? ?? 'mother');

    if (name.isEmpty || email.isEmpty || phone.isEmpty || password.isEmpty) {
      _showDialogInfo("Data Tidak Lengkap", "Data (Nama/Email/WA/Password) belum lengkap", isError: true);
      return;
    }

    setState(() => _submitting = true);
    final api = ApiClient();
    try {
      final res = await api.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );

      // Tangani akun yang sudah ada namun belum aktif
      final verificationMode = (res is Map && res['verificationMode'] is String)
          ? res['verificationMode'] as String
          : 'admin';
      final resCode = (res is Map && res['code'] is String) ? res['code'] as String : null;
      if (verificationMode == 'admin') {
        await _showPendingAdminDialog(
          title: resCode == 'ACCOUNT_NOT_ACTIVATED' ? 'Menunggu Verifikasi Admin' : 'Pendaftaran Berhasil',
          message: resCode == 'ACCOUNT_NOT_ACTIVATED'
              ? 'Akun Anda sudah terdaftar dan sedang menunggu verifikasi dari Admin/tim pendamping. Sambil menunggu, Anda dapat membaca materi melalui Mode Tamu.'
              : 'Akun Anda berhasil didaftarkan dan sedang menunggu verifikasi dari Admin/tim pendamping. Sambil menunggu, Anda tetap dapat membaca materi edukasi melalui Mode Tamu.',
        );
        return;
      }

      if (resCode == 'ACCOUNT_NOT_ACTIVATED') {
        await _showDialogInfo(
          "Akun Belum Aktif",
          "Nomor atau email ini sudah terdaftar namun belum diaktivasi. Silakan masuk atau aktivasi akun Anda dari halaman awal.",
          isError: false,
        );
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, Routes.start, (route) => false);
        return;
      }

      try {
        await api.sendOtpWhatsApp(phone);
      } catch (e) {
        if (!mounted) return;
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, Routes.activate, arguments: phone);
    } catch (e) {
      if (!mounted) return;

      // Handling Error Offline
      if (e is ApiError && e.status == 0) {
        _showDialogInfo("Gagal Daftar", "Tidak ada koneksi internet. Pendaftaran membutuhkan koneksi.", isError: true);
      } else if (e is ApiError) {
        final detail = e.detail;
        final code = (detail is Map && detail['code'] is String) ? detail['code'] as String : null;

        if (code == 'ACCOUNT_NOT_ACTIVATED') {
          await _showDialogInfo(
            "Akun Belum Aktif",
            "Nomor atau email ini sudah terdaftar namun belum diaktivasi. Silakan masuk atau aktivasi akun Anda dari halaman awal.",
            isError: false,
          );
          if (!mounted) return;
          Navigator.pushNamedAndRemoveUntil(context, Routes.start, (route) => false);
          return;
        }

        if (code == 'ACCOUNT_ALREADY_ACTIVE') {
          await _showDialogInfo("Info Akun", "Akun sudah terdaftar dan aktif. Silakan masuk melalui halaman awal.", isError: false);
          if (!mounted) return;
          Navigator.pushNamedAndRemoveUntil(context, Routes.start, (route) => false);
          return;
        }
        _showDialogInfo("Gagal Register", e.userFriendlyMessage, isError: true);
      } else {
        _showDialogInfo("Gagal Register", e.toString(), isError: true);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Informed Consent',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _loadingContent
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF10B981),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x08000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _ConsentHeader(date: _contentDate),
                          const Divider(height: 1, color: Color(0xFFE2E8F0)),
                          Expanded(
                            child: _ConsentText(
                              controller: _scroll,
                              text: _contentBody,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (!_atBottom && !_loadingContent)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_downward_rounded, size: 16, color: Color(0xFF475569)),
                        SizedBox(width: 6),
                        Text(
                          'Gulir ke bawah untuk menyetujui',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 50),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF475569),
                                side: const BorderSide(color: Color(0xFFCBD5E1)),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: _submitting
                                  ? null
                                  : () => Navigator.pushNamedAndRemoveUntil(context, Routes.start, (r) => false),
                              child: const Text('Tidak Setuju', textAlign: TextAlign.center),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 50),
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                disabledBackgroundColor: const Color(0xFFCBD5E1),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: (!_submitting && _atBottom) ? _agreeAndRegister : null,
                              child: _submitting
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Setuju', textAlign: TextAlign.center),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// Custom Header Widget
class _ConsentHeader extends StatelessWidget {
  final String date;
  const _ConsentHeader({required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(
            child: Text(
              'Penjelasan Penelitian',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Diperbarui: $date',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF475569),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Scrollable Text Widget
class _ConsentText extends StatelessWidget {
  final ScrollController? controller;
  final String text;
  const _ConsentText({this.controller, required this.text});

  @override
  Widget build(BuildContext context) {
    final List<String> lines = text.split('\n');
    return ListView.builder(
      controller: controller,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: lines.length,
      itemBuilder: (context, index) {
        final line = lines[index].trim();
        if (line.isEmpty) return const SizedBox(height: 12);
        final bool isHeader = line == line.toUpperCase() && line.length < 60 && line.length > 3;
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            line,
            textAlign: isHeader ? TextAlign.center : TextAlign.justify,
            style: TextStyle(
              fontSize: isHeader ? 16 : 15,
              fontWeight: isHeader ? FontWeight.w700 : FontWeight.w400,
              height: 1.6,
              color: isHeader ? const Color(0xFF0F172A) : const Color(0xFF334155),
            ),
          ),
        );
      },
    );
  }
}

const String _defaultConsentText = '''PENELITIAN TAHAP UJI COBA MODEL I-FINC BERBASIS APLIKASI MOBILE

Assalamualaikum Wr. Wb., Saya Eni Rahmawati merupakan mahasiswa akan mengadakan penelitian. Pada bagian ini, saya bermaksud mengadakan penelitian tentang Usability Testing terhadap Aplikasi Model Indonesian Family Integrated Neonatal Care (I-FINC) bermasis aplikasi mobile menggunakan smartphone. Penelitian ini bertujuan untuk mengetahui kelayakan dan kegunaan dari Model I-FINC dengan aplikasi interaktif. Saya memohon kesediaan Bapak/Ibu untuk menjadi responden dalam penelitian ini. Bapak/Ibu diminta untuk download aplikasi dari handphone kemudian Bapak/Ibu menggunakan aplikasi tersebut sesuai kebutuhan Bapak/Ibu. Bapak/Ibu menggunakan aplikasi tersebut selama 2-4 minggu kemudian pada sesi Bapak/Ibu akan diminta mengisi kuesioner. Kuesioner ini terdiri dari dua bagian, yaitu bagian yang pertama berisi tentang data biografi, bagian kedua berisi tentang kelayakan dan kegunaan dari aplikasi yang dibuat seperti adanya permasalahan dan kemudahan dalam menggunakan aplikasi. Waktu pengisian kuesioner termasuk penggunaan aplikasi kurang lebih selama 30 menit. Partisipasi Bapak/Ibu dalam penelitian ini bersifat sukarela dan tidak ada unsur paksaan sehingga Bapak/Ibu berhak memutuskan bersedia atau menolak untuk menjadi responden. Peneliti akan memberikan hak kepada responden apabila ingin mengundurkan diri dari penelitian. Penelitian ini tidak akan menimbulkan dampak negatif yang merugikan pekerjaan maupun kehidupan pribadi responden. Peneliti akan menjaga kerahasiaan data yang diperoleh, identitas responden tidak akan dicantumkan oleh peneliti baik dalam pelaporan maupun publikasi. Data yang diperoleh akan disimpan dengan pengamanan dan akses terbatas hanya untuk peneliti. Jika dikemudian hari Bapak/Ibu ingin menghapus data yang telah dimasukkan karena satu dan lain hal, saya dengan senang hati akan membantu.

Jika Bapak/Ibu tertarik untuk menjadi bagian dari penelitian ini, maka dapat dilanjutkan dengan mengisi lembar demografi partisipan dan menandatangani formulir persetujuan (informed consent) yang terlampir dengan surat ini. Jika merasa masih ada hal yang belum jelas atau belum dimengerti dengan baik, maka bapak/Ibu dapat menanyakan atau minta penjelasan dengan saya : Eni Rahmawati di 08986611977. Atas perhatian dan kerjasamanya saya ucapkan terimakasih.


Purwokerto, November 2025

Peneliti, 
Eni Rahmawati
''';