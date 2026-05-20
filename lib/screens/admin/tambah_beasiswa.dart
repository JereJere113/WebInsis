import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../models/beasiswa_model.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class TambahBeasiswa extends StatefulWidget {
  const TambahBeasiswa({super.key});

  @override
  State<TambahBeasiswa> createState() => _TambahBeasiswaState();
}

class _TambahBeasiswaState extends State<TambahBeasiswa> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _persyaratanController = TextEditingController();
  final _pengajuanKeController = TextEditingController();
  final _formatSuratController = TextEditingController();
  DateTime? _tanggalBuka;
  DateTime? _tanggalTutup;
  bool _isLoading = false;

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    _persyaratanController.dispose();
    _pengajuanKeController.dispose();
    _formatSuratController.dispose();
    super.dispose();
  }

  String _formatTanggal(DateTime? date) {
    if (date == null) return 'Pilih tanggal';
    final bulan = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${date.day} ${bulan[date.month]} ${date.year}';
  }

  Future<void> _pilihTanggal({required bool isBuka}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isBuka) {
          _tanggalBuka = picked;
        } else {
          _tanggalTutup = picked;
        }
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_tanggalBuka == null || _tanggalTutup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Tanggal buka dan tutup wajib diisi!'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
      return;
    }

    if (_tanggalTutup!.isBefore(_tanggalBuka!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Tanggal tutup tidak boleh sebelum tanggal buka!'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final beasiswa = Beasiswa(
        namaBeasiswa: _namaController.text.trim(),
        deskripsi: _deskripsiController.text.trim(),
        persyaratan: _persyaratanController.text.trim(),
        tanggalBuka: _tanggalBuka!.toIso8601String().split('T')[0],
        tanggalTutup: _tanggalTutup!.toIso8601String().split('T')[0],
        pengajuanKe: _pengajuanKeController.text.trim(),
        formatSurat: _formatSuratController.text.trim(),
        createdAt: DateTime.now().toIso8601String(),
      );

      final db = DatabaseHelper();
      await db.insertBeasiswa(beasiswa);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Beasiswa berhasil ditambahkan!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tambah Beasiswa'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionCard(
                    title: 'Informasi Dasar',
                    icon: Icons.info_outline,
                    children: [
                      _buildLabel('Nama Beasiswa'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _namaController,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Beasiswa KIP-K 2026',
                          prefixIcon: Icon(Icons.school_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nama beasiswa tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildLabel('Deskripsi'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _deskripsiController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Jelaskan tentang beasiswa ini...',
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Deskripsi tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    title: 'Periode Pendaftaran',
                    icon: Icons.calendar_today,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Tanggal Buka'),
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () => _pilihTanggal(isBuka: true),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today,
                                          size: 16,
                                          color: AppColors.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _formatTanggal(_tanggalBuka),
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: _tanggalBuka == null
                                                  ? Colors.grey
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Tanggal Tutup'),
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () => _pilihTanggal(isBuka: false),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today,
                                          size: 16,
                                          color: AppColors.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _formatTanggal(_tanggalTutup),
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: _tanggalTutup == null
                                                  ? Colors.grey
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    title: 'Persyaratan & Pengajuan',
                    icon: Icons.checklist,
                    children: [
                      _buildLabel('Persyaratan'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _persyaratanController,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          hintText:
                              'Contoh:\n1. IPK minimal 3.00\n2. Surat keterangan tidak mampu',
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Persyaratan tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildLabel('Pengajuan Ke'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _pengajuanKeController,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Bagian Kemahasiswaan',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Pengajuan ke tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    title: 'Format Surat',
                    icon: Icons.description_outlined,
                    children: [
                      _buildLabel('Isi Format Surat'),
                      const SizedBox(height: 4),
                      const Text(
                        'Tulis format/template surat yang perlu disiapkan mahasiswa',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _formatSuratController,
                        maxLines: 10,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                        ),
                        decoration: const InputDecoration(
                          hintText:
                              'SURAT PERMOHONAN BEASISWA\n\nYang bertanda tangan di bawah ini:\nNama : ...\nNIM  : ...\n\nDst...',
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Format surat tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'Simpan Beasiswa',
                    onPressed: _simpan,
                    isLoading: _isLoading,
                    icon: Icons.save,
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}
