import 'package:card_finder_domain/card_finder_domain.dart';
import 'package:flutter/material.dart';

import '../../services/lost_card_api.dart';

class ReportLostCardPage extends StatefulWidget {
  const ReportLostCardPage({super.key});

  @override
  State<ReportLostCardPage> createState() => _ReportLostCardPageState();
}

class _ReportLostCardPageState extends State<ReportLostCardPage> {
  final _formKey = GlobalKey<FormState>();
  final _api = LostCardApi();
  final _issuerController = TextEditingController();
  final _lastFourController = TextEditingController();
  final _locationController = TextEditingController();
  final _contactController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _issuerController.dispose();
    _lastFourController.dispose();
    _locationController.dispose();
    _contactController.dispose();
    _api.close();
    super.dispose();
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
      final report = await _api.createLostCardReport(
        LostCardReportDraft(
          issuer: _issuerController.text.trim(),
          cardLastFour: _lastFourController.text.trim(),
          locationDescription: _locationController.text.trim(),
          contactChannel: _contactController.text.trim(),
          lostAt: DateTime.now(),
        ),
      );
      _formKey.currentState!.reset();
      _issuerController.clear();
      _lastFourController.clear();
      _locationController.clear();
      _contactController.clear();
      messenger.showSnackBar(
        SnackBar(content: Text('신고가 접수되었습니다. ID: ${report.id}')),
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
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            '분실 카드 신고',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            '카드 전체 번호는 입력하지 말고 마지막 4자리만 입력하세요.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _issuerController,
                  decoration: const InputDecoration(
                    labelText: '카드사',
                    hintText: '예: 신한, 현대, 국민',
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _lastFourController,
                  decoration: const InputDecoration(
                    labelText: '마지막 4자리',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (!isValidCardLastFour(text)) {
                      return '숫자 4자리를 입력하세요.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: '분실 위치',
                    hintText: '예: 강남역 2번 출구 근처',
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _contactController,
                  decoration: const InputDecoration(
                    labelText: '연락 채널',
                    hintText: '마스킹된 전화번호 또는 이메일',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isSubmitting ? null : _submit,
                    icon: _isSubmitting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                    label: const Text('신고 접수'),
                  ),
                ),
              ],
            ),
          ),
        ],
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
