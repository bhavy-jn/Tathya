import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import 'app_button.dart';

class AppSearchInput extends StatefulWidget {
  final String hintText;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onSecondaryAction;
  final String primaryButtonText;
  final String secondaryButtonText;
  final bool showSecondaryButton;
  final TextEditingController? controller;

  const AppSearchInput({
    super.key,
    this.hintText = 'Search any product, brand or category...',
    this.onSubmitted,
    this.onSecondaryAction,
    this.primaryButtonText = 'Investigate Product',
    this.secondaryButtonText = 'Discover Market Demand',
    this.showSecondaryButton = true,
    this.controller,
  });

  @override
  State<AppSearchInput> createState() => _AppSearchInputState();
}

class _AppSearchInputState extends State<AppSearchInput> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) setState(() => _showSuggestions = false);
        });
      }
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSearch(String query) {
    setState(() => _showSuggestions = false);
    _focusNode.unfocus();
    if (widget.onSubmitted != null) {
      widget.onSubmitted!(query);
    }
  }

  Widget _buildTextField(bool showShortcutChip) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      style: AppTypography.bodyLarge.copyWith(
        color: AppColors.textDarkPrimary,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: AppTypography.bodyLarge.copyWith(
          color: AppColors.textDarkMuted,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, size: 20),
                color: AppColors.textDarkMuted,
                onPressed: () {
                  _controller.clear();
                  setState(() {});
                },
              )
            : (showShortcutChip
                ? Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundBeige,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.cardBorderLight),
                    ),
                    child: Text(
                      'Ctrl K',
                      style: AppTypography.monoLabel.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : null),
      ),
      onChanged: (val) {
        setState(() {
          _showSuggestions = val.isNotEmpty;
        });
      },
      onTap: () {
        setState(() {
          _showSuggestions = true;
        });
      },
      onSubmitted: _handleSearch,
    );
  }

  Widget _buildActionButtons(bool showSecondary) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (showSecondary)
          AppButton(
            text: widget.secondaryButtonText,
            variant: AppButtonVariant.secondary,
            height: 44,
            onPressed: widget.onSecondaryAction,
          ),
        AppButton(
          text: widget.primaryButtonText,
          variant: AppButtonVariant.primary,
          icon: Icons.auto_awesome,
          height: 44,
          onPressed: () => _handleSearch(_controller.text),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.mossGreen.withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkGreen.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 760;
              final showSecondary = widget.showSecondaryButton &&
                  MediaQuery.of(context).size.width > 768 &&
                  constraints.maxWidth >= 420;
              final showShortcut = constraints.maxWidth >= 440;

              if (isWide) {
                return Row(
                  children: [
                    const SizedBox(width: 14),
                    const Icon(
                      Icons.search,
                      color: AppColors.darkGreen,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextField(showShortcut)),
                    const SizedBox(width: 8),
                    _buildActionButtons(showSecondary),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.search,
                        color: AppColors.darkGreen,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: _buildTextField(showShortcut)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _buildActionButtons(showSecondary),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (_showSuggestions) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorderLight),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkGreen.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Text(
                    'SUGGESTED INTELLIGENCE SEARCHES',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.mossGreen,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const Divider(height: 8),
                ...AppConstants.sampleSearches.map((sample) {
                  return ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.history_toggle_off,
                      size: 18,
                      color: AppColors.midnightGreen,
                    ),
                    title: Text(
                      sample,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDarkPrimary,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.north_west,
                      size: 14,
                      color: AppColors.textDarkMuted,
                    ),
                    onTap: () {
                      _controller.text = sample;
                      _handleSearch(sample);
                    },
                  );
                }),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
