import 'package:card_finder_domain/card_finder_domain.dart';
import 'package:flutter/material.dart';

import '../../services/lost_card_api.dart';

class CardsPage extends StatefulWidget {
  const CardsPage({super.key});

  @override
  State<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends State<CardsPage> {
  final _api = LostCardApi();
  List<RegisteredCard> _cards = const [];
  String? _loadError;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  Future<void> _loadCards() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    final messenger = ScaffoldMessenger.of(context);
    try {
      final cards = await _api.listRegisteredCards();
      if (!mounted) {
        return;
      }
      setState(() {
        _cards = cards;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error.message;
        });
      }
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddCard() async {
    final card = await Navigator.of(context).push<RegisteredCard>(
      MaterialPageRoute(
        builder: (context) => const _AddCardPage(),
      ),
    );

    if (card == null || !mounted) {
      return;
    }

    setState(() {
      _cards = [card, ..._cards];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${card.ownerName}님의 카드가 등록되었습니다.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadCards,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '내 카드',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _cards.isEmpty ? '등록된 카드가 없습니다' : '${_cards.length}장 등록됨',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF687381),
                            ),
                      ),
                    ],
                  ),
                ),
                _AddButton(onPressed: _openAddCard),
              ],
            ),
            const SizedBox(height: 22),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_loadError != null)
              _LoadErrorState(
                message: _loadError!,
                onRetry: _loadCards,
              )
            else if (_cards.isEmpty)
              _EmptyState(onAdd: _openAddCard)
            else
              ..._cards.map((card) => _RegisteredCardTile(card: card)),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF315C54),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18),
        child: const SizedBox.square(
          dimension: 46,
          child: Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}

class _LoadErrorState extends StatelessWidget {
  const _LoadErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E7EE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.wifi_off, color: Color(0xFFC2413D), size: 34),
          const SizedBox(height: 16),
          Text(
            '카드를 불러오지 못했어요.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF687381),
                  height: 1.45,
                ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('다시 시도'),
          ),
        ],
      ),
    );
  }
}

class _RegisteredCardTile extends StatelessWidget {
  const _RegisteredCardTile({required this.card});

  final RegisteredCard card;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2E554E),
            Color(0xFF3E6D7A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F315C54),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.credit_card, color: Colors.white),
              ),
              const Spacer(),
              Text(
                maskCardLastFour(card.cardLastFour),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            card.ownerName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            card.ownerNameEnglish,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.76),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E7EE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.credit_card_off, color: Color(0xFF315C54), size: 34),
          const SizedBox(height: 16),
          Text(
            '아직 등록한 카드가 없어요.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '카드를 등록해두면 습득 신고가 들어왔을 때 바로 알림을 받을 수 있습니다.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF687381),
                  height: 1.45,
                ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('카드 등록'),
          ),
        ],
      ),
    );
  }
}

class _AddCardPage extends StatefulWidget {
  const _AddCardPage();

  @override
  State<_AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<_AddCardPage> {
  final _formKey = GlobalKey<FormState>();
  final _api = LostCardApi();
  final _cardNumberController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _ownerNameEnglishController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _ownerNameController.dispose();
    _ownerNameEnglishController.dispose();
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
      final card = await _api.createRegisteredCard(
        RegisteredCardDraft(
          cardNumber: _cardNumberController.text,
          ownerName: _ownerNameController.text.trim(),
          ownerNameEnglish: _ownerNameEnglishController.text.trim(),
          deviceToken: 'local-development-token',
        ),
      );
      if (mounted) {
        Navigator.of(context).pop(card);
      }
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
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  tooltip: '뒤로',
                ),
                const SizedBox(width: 4),
                Text(
                  '카드 등록',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 22),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _cardNumberController,
                    decoration: const InputDecoration(
                      labelText: '카드번호 16자리',
                    ),
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (!isValidCardNumber(value ?? '')) {
                        return '숫자 16자리를 입력하세요.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ownerNameController,
                    decoration: const InputDecoration(labelText: '이름'),
                    textInputAction: TextInputAction.next,
                    validator: _requiredValidator,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ownerNameEnglishController,
                    decoration: const InputDecoration(labelText: '영문 이름'),
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
                    validator: _requiredValidator,
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submit,
                      icon: _isSubmitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: const Text('등록 완료'),
                    ),
                  ),
                ],
              ),
            ),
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
