import 'package:flutter/material.dart';

import '../data/card_issuers.dart';

class CardIssuerInput extends StatefulWidget {
  const CardIssuerInput({
    required this.controller,
    super.key,
    this.labelText = '카드사',
    this.validator,
  });

  final TextEditingController controller;
  final String labelText;
  final String? Function(String?)? validator;

  @override
  State<CardIssuerInput> createState() => _CardIssuerInputState();
}

class _CardIssuerInputState extends State<CardIssuerInput> {
  final _focusNode = FocusNode();
  final _searchController = SearchController();
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncFromInputController);
    _syncFromInputController();
  }

  @override
  void didUpdateWidget(CardIssuerInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) {
      return;
    }

    oldWidget.controller.removeListener(_syncFromInputController);
    widget.controller.addListener(_syncFromInputController);
    _syncFromInputController();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncFromInputController);
    _focusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      optionsMaxHeight: 220,
      optionsBuilder: (textEditingValue) {
        return filterCreditCardIssuers(textEditingValue.text, limit: 6);
      },
      onSelected: _selectIssuer,
      fieldViewBuilder: (
        context,
        textEditingController,
        focusNode,
        onFieldSubmitted,
      ) {
        return TextFormField(
          controller: textEditingController,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: widget.labelText,
            suffixIcon: _IssuerSearchButton(
              controller: _searchController,
              initialQuery: widget.controller.text,
              onSelected: _selectIssuer,
            ),
          ),
          textInputAction: TextInputAction.next,
          validator: widget.validator ?? _requiredValidator,
        );
      },
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '필수 항목입니다.';
    }
    return null;
  }

  void _syncFromInputController() {
    if (_isSyncing || _searchController.text == widget.controller.text) {
      return;
    }

    _isSyncing = true;
    _searchController.text = widget.controller.text;
    _isSyncing = false;
  }

  void _selectIssuer(String issuer) {
    _isSyncing = true;
    widget.controller.text = issuer;
    _searchController.text = issuer;
    _isSyncing = false;
  }
}

class _IssuerSearchButton extends StatelessWidget {
  const _IssuerSearchButton({
    required this.controller,
    required this.initialQuery,
    required this.onSelected,
  });

  final SearchController controller;
  final String initialQuery;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SearchAnchor(
      searchController: controller,
      viewHintText: '카드사 검색',
      builder: (context, controller) {
        return IconButton(
          onPressed: () {
            controller.text = initialQuery;
            controller.openView();
          },
          tooltip: '카드사 검색',
          icon: const Icon(Icons.search),
        );
      },
      suggestionsBuilder: (context, controller) {
        final suggestions = filterCreditCardIssuers(controller.text);

        return [
          for (final issuer in suggestions)
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: Text(issuer),
              onTap: () {
                onSelected(issuer);
                controller.closeView(issuer);
              },
            ),
        ];
      },
    );
  }
}
