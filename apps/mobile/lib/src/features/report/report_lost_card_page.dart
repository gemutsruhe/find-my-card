import 'package:card_finder_domain/card_finder_domain.dart';
import 'package:flutter/material.dart';

import '../../services/lost_card_api.dart';
import '../../widgets/card_issuer_input.dart';
import '../../widgets/card_number_input.dart';
import 'storage_location_picker_page.dart';

class ReportLostCardPage extends StatefulWidget {
  const ReportLostCardPage({super.key});

  @override
  State<ReportLostCardPage> createState() => _ReportLostCardPageState();
}

class _ReportLostCardPageState extends State<ReportLostCardPage> {
  final _formKey = GlobalKey<FormState>();
  final _api = LostCardApi();
  final _cardNumberController = TextEditingController();
  final _cardIssuerController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _ownerNameEnglishController = TextEditingController();
  final _storageNameController = TextEditingController();
  final _storageAddressController = TextEditingController();
  final _storageNoteController = TextEditingController();
  final _reporterContactController = TextEditingController();
  List<LostCardReport> _reports = const [];
  double? _storageLatitude;
  double? _storageLongitude;
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _cardIssuerController.dispose();
    _ownerNameController.dispose();
    _ownerNameEnglishController.dispose();
    _storageNameController.dispose();
    _storageAddressController.dispose();
    _storageNoteController.dispose();
    _reporterContactController.dispose();
    _api.close();
    super.dispose();
  }

  Future<void> _loadReports() async {
    setState(() {
      _isLoading = true;
    });

    final messenger = ScaffoldMessenger.of(context);
    try {
      final reports = await _api.listFoundCardReports();
      if (!mounted) {
        return;
      }
      setState(() {
        _reports = reports;
      });
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _pickStorageLocation() async {
    final selection = await Navigator.of(context).push<StorageLocationSelection>(
      MaterialPageRoute(
        builder: (context) => const StorageLocationPickerPage(),
      ),
    );

    if (selection == null || !mounted) {
      return;
    }

    setState(() {
      _storageNameController.text = selection.name;
      _storageAddressController.text = selection.address ?? '';
      _storageLatitude = selection.latitude;
      _storageLongitude = selection.longitude;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final messenger = ScaffoldMessenger.of(context);
    try {
      final report = await _api.createFoundCardReport(
        LostCardReportDraft(
          cardNumber: _cardNumberController.text,
          cardIssuer: _cardIssuerController.text.trim(),
          ownerName: _ownerNameController.text.trim(),
          ownerNameEnglish: _ownerNameEnglishController.text.trim(),
          storageLocationName: _storageNameController.text.trim(),
          storageAddress: _storageAddressController.text.trim(),
          storageLatitude: _storageLatitude,
          storageLongitude: _storageLongitude,
          storageNote: _storageNoteController.text.trim(),
          reporterContactChannel: _reporterContactController.text.trim(),
          foundAt: DateTime.now(),
        ),
      );

      _formKey.currentState!.reset();
      _cardNumberController.clear();
      _cardIssuerController.clear();
      _ownerNameController.clear();
      _ownerNameEnglishController.clear();
      _storageNameController.clear();
      _storageAddressController.clear();
      _storageNoteController.clear();
      _reporterContactController.clear();
      _storageLatitude = null;
      _storageLongitude = null;

      if (mounted) {
        setState(() {
          _reports = [report, ..._reports];
        });
      }

      messenger.showSnackBar(
        SnackBar(content: Text('습득 신고가 접수되었습니다.')),
      );
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadReports,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              '습득 신고',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FormSectionTitle(
                    title: '카드 정보',
                    icon: Icons.credit_card,
                  ),
                  const SizedBox(height: 12),
                  CardNumberInput(
                    controller: _cardNumberController,
                  ),
                  const SizedBox(height: 12),
                  CardIssuerInput(
                    controller: _cardIssuerController,
                    validator: _requiredValidator,
                  ),
                  const SizedBox(height: 24),
                  _FormSectionTitle(
                    title: '보관 정보',
                    icon: Icons.place,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _storageNameController,
                    decoration: InputDecoration(
                      labelText: '보관 장소',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: _pickStorageLocation,
                        tooltip: '지도에서 선택',
                        icon: const Icon(Icons.map),
                      ),
                    ),
                    textInputAction: TextInputAction.next,
                    validator: _requiredValidator,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _storageAddressController,
                    decoration: const InputDecoration(
                      labelText: '보관 주소',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _storageNoteController,
                    decoration: const InputDecoration(
                      labelText: '보관 메모',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  _FormSectionTitle(
                    title: '추가 정보',
                    icon: Icons.more_horiz,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ownerNameController,
                    decoration: const InputDecoration(
                      labelText: '이름',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ownerNameEnglishController,
                    decoration: const InputDecoration(
                      labelText: '영문 이름',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _reporterContactController,
                    decoration: const InputDecoration(
                      labelText: '신고자 연락 채널',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submit,
                      icon: _isSubmitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.report),
                      label: const Text('습득 신고'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Text(
                  '신고 내역',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                IconButton(
                  onPressed: _isLoading ? null : _loadReports,
                  tooltip: '새로고침',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_reports.isEmpty)
              const _EmptyState()
            else
              ..._reports.map((report) => _ReportTile(report: report)),
          ],
        ),
      ),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '필수 항목입니다.';
    }
    return null;
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({required this.report});

  final LostCardReport report;

  @override
  Widget build(BuildContext context) {
    final title =
        '${_reportCardLabel(report)} · ${maskCardLastFour(report.cardLastFour)}';
    final subtitle = _reportSubtitle(report);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(
          report.status == LostCardReportStatus.matched
              ? Icons.notifications_active
              : Icons.credit_card_off,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _FormSectionTitle extends StatelessWidget {
  const _FormSectionTitle({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF315C54)),
        const SizedBox(width: 6),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: const Color(0xFF315C54),
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

String _reportCardLabel(LostCardReport report) {
  final issuer = report.cardIssuer?.trim();
  if (issuer != null && issuer.isNotEmpty) {
    return issuer;
  }

  return '카드';
}

String _reportSubtitle(LostCardReport report) {
  final ownerName = report.ownerName?.trim();
  if (ownerName != null && ownerName.isNotEmpty) {
    return '$ownerName · ${report.storageLocationName}';
  }

  return report.storageLocationName;
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.fact_check_outlined),
        title: Text('신고 내역이 없습니다.'),
      ),
    );
  }
}
