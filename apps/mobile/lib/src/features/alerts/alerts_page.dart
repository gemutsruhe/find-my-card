import 'package:card_finder_domain/card_finder_domain.dart';
import 'package:flutter/material.dart';

import '../../services/lost_card_api.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  final _formKey = GlobalKey<FormState>();
  final _api = LostCardApi();
  final _regionController = TextEditingController();
  final _issuerController = TextEditingController();
  final _lastFourController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _regionController.dispose();
    _issuerController.dispose();
    _lastFourController.dispose();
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
      final subscription = await _api.createAlertSubscription(
        AlertSubscriptionDraft(
          region: _regionController.text.trim(),
          issuer: _issuerController.text.trim(),
          cardLastFour: _lastFourController.text.trim(),
          deviceToken: 'local-development-token',
        ),
      );
      messenger.showSnackBar(
        SnackBar(content: Text('알림 조건이 등록되었습니다. ID: ${subscription.id}')),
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
            '알림 조건',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            '지역은 필수이고 카드사와 마지막 4자리는 선택입니다.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _regionController,
                  decoration: const InputDecoration(
                    labelText: '지역',
                    hintText: '예: 서울 강남구',
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return '지역을 입력하세요.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _issuerController,
                  decoration: const InputDecoration(
                    labelText: '카드사',
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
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
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isNotEmpty && !isValidCardLastFour(text)) {
                      return '숫자 4자리만 입력할 수 있습니다.';
                    }
                    return null;
                  },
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
                        : const Icon(Icons.notifications_active),
                    label: const Text('알림 등록'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
