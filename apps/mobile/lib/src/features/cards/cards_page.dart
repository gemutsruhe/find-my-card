import 'package:card_finder_domain/card_finder_domain.dart';
import 'package:flutter/material.dart';

import '../../services/lost_card_api.dart';
import '../../widgets/card_issuer_input.dart';
import '../../widgets/card_number_input.dart';

class CardsPage extends StatefulWidget {
  const CardsPage({super.key});

  @override
  State<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends State<CardsPage> {
  final _api = LostCardApi();
  List<RegisteredCard> _cards = const [];
  final Set<String> _deletingCardIds = <String>{};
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
      SnackBar(content: Text('${_cardDisplayName(card)} 등록이 완료되었습니다.')),
    );
  }

  Future<void> _confirmDeleteCard(RegisteredCard card) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('카드 삭제'),
          content: Text('${_cardDisplayName(card)}을(를) 삭제할까요?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('삭제'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) {
      return;
    }

    await _deleteCard(card);
  }

  Future<void> _deleteCard(RegisteredCard card) async {
    setState(() {
      _deletingCardIds.add(card.id);
    });

    final messenger = ScaffoldMessenger.of(context);
    try {
      await _api.deleteRegisteredCard(card.id);
      if (!mounted) {
        return;
      }

      setState(() {
        _cards = _cards.where((item) => item.id != card.id).toList();
      });
      messenger.showSnackBar(
        SnackBar(content: Text('${_cardDisplayName(card)}이(가) 삭제되었습니다.')),
      );
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() {
          _deletingCardIds.remove(card.id);
        });
      }
    }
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
              ..._cards.map(
                (card) => _RegisteredCardTile(
                  card: card,
                  isDeleting: _deletingCardIds.contains(card.id),
                  onDelete: () => _confirmDeleteCard(card),
                ),
              ),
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
  const _RegisteredCardTile({
    required this.card,
    required this.isDeleting,
    required this.onDelete,
  });

  final RegisteredCard card;
  final bool isDeleting;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final issuer = card.cardIssuer?.trim();
    final ownerLabel = _cardOwnerLabel(card);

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
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  issuer == null || issuer.isEmpty ? '카드' : issuer,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                maskCardLastFour(card.cardLastFour),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: isDeleting ? null : onDelete,
                tooltip: '삭제',
                color: Colors.white,
                icon: isDeleting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            _cardDisplayName(card),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          if (ownerLabel.isNotEmpty)
            Text(
              ownerLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
  final _cardNicknameController = TextEditingController();
  final _cardIssuerController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _ownerNameEnglishController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _cardNicknameController.dispose();
    _cardIssuerController.dispose();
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
          cardNickname: _cardNicknameController.text,
          cardIssuer: _cardIssuerController.text,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FormSectionTitle(
                    title: '기본 정보',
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
                    title: '추가 정보',
                    icon: Icons.more_horiz,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _cardNicknameController,
                    decoration: const InputDecoration(labelText: '카드 별칭'),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ownerNameController,
                    decoration: const InputDecoration(labelText: '이름'),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ownerNameEnglishController,
                    decoration: const InputDecoration(labelText: '영문 이름'),
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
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

String _cardDisplayName(RegisteredCard card) {
  final nickname = card.cardNickname?.trim();
  if (nickname != null && nickname.isNotEmpty) {
    return nickname;
  }

  final ownerName = card.ownerName?.trim();
  if (ownerName != null && ownerName.isNotEmpty) {
    return '$ownerName님의 카드';
  }

  final issuer = card.cardIssuer?.trim();
  if (issuer != null && issuer.isNotEmpty) {
    return '$issuer 카드';
  }

  return '내 카드';
}

String _cardOwnerLabel(RegisteredCard card) {
  final labels = [
    card.ownerName?.trim(),
    card.ownerNameEnglish?.trim(),
  ].where((label) => label != null && label.isNotEmpty).cast<String>();

  return labels.join(' · ');
}
