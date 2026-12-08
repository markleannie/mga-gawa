import 'package:flutter/material.dart';

/// Search field used on Home and Discover.
///
/// Home passes [onTap] to act as a shortcut into Discover; Discover passes
/// [onChanged]/[onSubmitted] to run a real local search.
class SearchBarWidget extends StatefulWidget {
  const SearchBarWidget({
    super.key,
    this.hintText = 'Maghanap ng kuwento...',
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.controller,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final String hintText;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;
  final EdgeInsetsGeometry padding;

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final _ownedController = TextEditingController();
  TextEditingController get _controller =>
      widget.controller ?? _ownedController;

  @override
  void dispose() {
    _ownedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditable = widget.onChanged != null || widget.onSubmitted != null;

    final field = TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      readOnly: !isEditable,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: Icon(
          Icons.search_rounded,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        suffixIcon: isEditable
            ? IconButton(
                tooltip: 'Alisin ang paghahanap',
                onPressed: () {
                  _controller.clear();
                  if (widget.onChanged != null) {
                    widget.onChanged!('');
                  } else {
                    widget.onSubmitted?.call('');
                  }
                },
                icon: Icon(Icons.close_rounded,
                    color: theme.colorScheme.onSurfaceVariant),
              )
            : Icon(Icons.arrow_forward_rounded,
                color: theme.colorScheme.onSurfaceVariant),
      ),
    );

    return Padding(
      padding: widget.padding,
      child: isEditable
          ? field
          : InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(16),
              // A read-only field should not steal focus or show a cursor.
              child: IgnorePointer(child: field),
            ),
    );
  }
}
