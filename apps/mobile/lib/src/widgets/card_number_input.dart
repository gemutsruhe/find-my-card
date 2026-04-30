import 'package:card_finder_domain/card_finder_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CardNumberInput extends StatefulWidget {
  const CardNumberInput({
    required this.controller,
    super.key,
    this.labelText = '카드번호',
    this.validator,
  });

  final TextEditingController controller;
  final String labelText;
  final String? Function(String?)? validator;

  @override
  State<CardNumberInput> createState() => _CardNumberInputState();
}

class _CardNumberInputState extends State<CardNumberInput> {
  static const _segmentCount = 4;
  static const _segmentLength = 4;

  final _segmentControllers = List.generate(
    _segmentCount,
    (_) => TextEditingController(),
  );
  final _focusNodes = List.generate(_segmentCount, (_) => FocusNode());

  FormFieldState<String>? _fieldState;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncFromController);
    _syncFromController();
  }

  @override
  void didUpdateWidget(CardNumberInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) {
      return;
    }

    oldWidget.controller.removeListener(_syncFromController);
    widget.controller.addListener(_syncFromController);
    _syncFromController();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncFromController);
    for (final controller in _segmentControllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: normalizeCardNumber(widget.controller.text),
      validator: widget.validator ?? _defaultValidator,
      builder: (field) {
        _fieldState = field;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.labelText,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF687381),
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var index = 0; index < _segmentCount; index++) ...[
                  Expanded(
                    child: TextField(
                      controller: _segmentControllers[index],
                      focusNode: _focusNodes[index],
                      decoration: const InputDecoration(
                        hintText: '0000',
                        counterText: '',
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      textAlign: TextAlign.center,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onChanged: (value) => _handleSegmentChanged(
                        index,
                        value,
                      ),
                    ),
                  ),
                  if (index != _segmentCount - 1) const SizedBox(width: 8),
                ],
              ],
            ),
            if (field.hasError) ...[
              const SizedBox(height: 8),
              Text(
                field.errorText!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  String? _defaultValidator(String? value) {
    if (!isValidCardNumber(value ?? '')) {
      return '숫자 16자리를 입력하세요.';
    }
    return null;
  }

  void _syncFromController() {
    if (_isSyncing) {
      return;
    }

    final digits = normalizeCardNumber(widget.controller.text);
    _isSyncing = true;
    _setSegmentsFromDigits(digits);
    _isSyncing = false;
    _fieldState?.didChange(digits);
  }

  void _handleSegmentChanged(int index, String value) {
    if (_isSyncing) {
      return;
    }

    final digits = normalizeCardNumber(value);
    if (digits.length > _segmentLength) {
      _applyPastedDigits(index, digits);
      return;
    }

    _isSyncing = true;
    _setSegmentText(index, digits);
    final cardNumber = _joinedCardNumber();
    _setOuterController(cardNumber);
    _isSyncing = false;
    _fieldState?.didChange(cardNumber);

    if (digits.length == _segmentLength && index < _segmentCount - 1) {
      _focusNodes[index + 1].requestFocus();
    }
  }

  void _applyPastedDigits(int startIndex, String digits) {
    _isSyncing = true;

    var cursor = 0;
    for (var index = startIndex; index < _segmentCount; index++) {
      if (cursor >= digits.length) {
        _setSegmentText(index, '');
        continue;
      }

      final nextCursor = _nextSegmentCursor(cursor, digits.length);
      _setSegmentText(index, digits.substring(cursor, nextCursor));
      cursor = nextCursor;
    }

    final cardNumber = _joinedCardNumber();
    _setOuterController(cardNumber);
    _isSyncing = false;
    _fieldState?.didChange(cardNumber);

    final nextFocusIndex = _firstIncompleteSegmentIndex() ?? _segmentCount - 1;
    _focusNodes[nextFocusIndex].requestFocus();
  }

  void _setSegmentsFromDigits(String digits) {
    var cursor = 0;
    for (var index = 0; index < _segmentCount; index++) {
      final nextCursor = _nextSegmentCursor(cursor, digits.length);
      _setSegmentText(index, digits.substring(cursor, nextCursor));
      cursor = nextCursor;
    }
  }

  int _nextSegmentCursor(int cursor, int textLength) {
    final nextCursor = cursor + _segmentLength;
    return nextCursor > textLength ? textLength : nextCursor;
  }

  int? _firstIncompleteSegmentIndex() {
    for (var index = 0; index < _segmentCount; index++) {
      if (_segmentControllers[index].text.length < _segmentLength) {
        return index;
      }
    }
    return null;
  }

  String _joinedCardNumber() {
    return _segmentControllers.map((controller) => controller.text).join();
  }

  void _setOuterController(String value) {
    if (widget.controller.text == value) {
      return;
    }

    widget.controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _setSegmentText(int index, String value) {
    final clipped = value.length > _segmentLength
        ? value.substring(0, _segmentLength)
        : value;
    final controller = _segmentControllers[index];
    if (controller.text == clipped) {
      return;
    }

    controller.value = TextEditingValue(
      text: clipped,
      selection: TextSelection.collapsed(offset: clipped.length),
    );
  }
}
