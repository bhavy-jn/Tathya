import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';

class SettingsPlaceholderScreen extends StatefulWidget {
  const SettingsPlaceholderScreen({super.key});

  @override
  State<SettingsPlaceholderScreen> createState() =>
      _SettingsPlaceholderScreenState();
}

class _SettingsPlaceholderScreenState
    extends State<SettingsPlaceholderScreen> {
  final _scrapingdogController = TextEditingController();
  final _supabaseUrlController = TextEditingController();
  final _fastApiController = TextEditingController();

  bool _notifications = true;
  bool _emailAlerts = false;
  bool _autoSave = true;
  bool _showApiKey = false;
  bool _isSaving = false;

  String _selectedTheme = 'Botanical Light';
  final String _selectedPlan = 'Hackathon Edition';

  @override
  void dispose() {
    _scrapingdogController.dispose();
    _supabaseUrlController.dispose();
    _fastApiController.dispose();
    super.dispose();
  }

  void _saveSettings() async {
    setState(() => _isSaving = true);

    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved for this session.'),
        backgroundColor: AppColors.darkGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 28),

              _buildPlanCard(),
              const SizedBox(height: 24),

              _buildSectionTitle(
                'API & Integrations',
                'Manage your intelligence engine connections.',
                Icons.api_outlined,
              ),
              const SizedBox(height: 14),

              _buildApiSettings(),
              const SizedBox(height: 28),

              _buildSectionTitle(
                'Preferences',
                'Customize your Tathya experience.',
                Icons.tune_rounded,
              ),
              const SizedBox(height: 14),

              _buildPreferences(),
              const SizedBox(height: 28),

              _buildSectionTitle(
                'Notifications',
                'Choose which updates you want to receive.',
                Icons.notifications_none_rounded,
              ),
              const SizedBox(height: 14),

              _buildNotifications(),
              const SizedBox(height: 28),

              _buildSectionTitle(
                'About Tathya',
                'Platform information and application status.',
                Icons.info_outline_rounded,
              ),
              const SizedBox(height: 14),

              _buildAboutCard(),
              const SizedBox(height: 28),

              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkGreen,
                    foregroundColor: AppColors.beige,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 17,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _isSaving
                      ? const SizedBox(
                    height: 17,
                    width: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.beige,
                    ),
                  )
                      : const Icon(Icons.save_outlined, size: 18),
                  label: Text(
                    _isSaving ? 'Saving...' : 'Save Settings',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.beige,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Platform Settings',
          style: AppTypography.displayLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Configure integrations, preferences and your Tathya workspace.',
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(
              Icons.settings_outlined,
              size: 16,
              color: AppColors.mossGreen,
            ),
            const SizedBox(width: 8),
            Text(
              'SYSTEM PREFERENCES',
              style: AppTypography.monoLabel.copyWith(
                color: AppColors.mossGreen,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlanCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 500;

          return Flex(
            direction: compact ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: compact
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: compact ? 0 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR WORKSPACE',
                      style: AppTypography.monoLabel.copyWith(
                        color: AppColors.textLightMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tathya Intelligence',
                      style: AppTypography.titleLarge.copyWith(
                        color: AppColors.beige,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Three engines. One intelligence platform.',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textLightPrimary.withValues(
                          alpha: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (compact) const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.beige.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.beige.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  _selectedPlan,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.beige,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(
      String title,
      String subtitle,
      IconData icon,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surfaceBeigeLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.darkGreen, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.titleMedium),
              const SizedBox(height: 3),
              Text(subtitle, style: AppTypography.bodySmall),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildApiSettings() {
    return Column(
      children: [
        _buildIntegrationCard(
          title: 'Scrapingdog API',
          description: 'Public web data collection and search integration.',
          icon: Icons.travel_explore_rounded,
          color: AppColors.mossGreen,
          controller: _scrapingdogController,
          hint: 'Enter your Scrapingdog API key',
          obscure: !_showApiKey,
          suffix: IconButton(
            onPressed: () {
              setState(() => _showApiKey = !_showApiKey);
            },
            icon: Icon(
              _showApiKey
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppColors.textDarkMuted,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _buildIntegrationCard(
          title: 'Supabase',
          description: 'Database and authentication configuration.',
          icon: Icons.storage_rounded,
          color: AppColors.midnightGreen,
          controller: _supabaseUrlController,
          hint: 'https://your-project.supabase.co',
        ),
        const SizedBox(height: 14),
        _buildIntegrationCard(
          title: 'Python FastAPI',
          description: 'Backend intelligence processing endpoint.',
          icon: Icons.code_rounded,
          color: AppColors.rosyBrown,
          controller: _fastApiController,
          hint: 'http://localhost:8000',
        ),
      ],
    );
  }

  Widget _buildIntegrationCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
    Widget? suffix,
  }) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.titleSmall),
                    const SizedBox(height: 3),
                    Text(description, style: AppTypography.bodySmall),
                  ],
                ),
              ),
              _statusBadge('Not Connected'),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: controller,
            obscureText: obscure,
            style: AppTypography.bodyMedium,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTypography.bodySmall,
              suffixIcon: suffix,
              filled: true,
              fillColor: AppColors.backgroundBeige,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.cardBorderLight,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.mossGreen,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferences() {
    return _buildCard(
      child: Column(
        children: [
          _buildDropdownRow(
            icon: Icons.palette_outlined,
            title: 'Appearance',
            subtitle: 'Choose your workspace theme.',
            value: _selectedTheme,
            options: const [
              'Botanical Light',
              'Botanical Dark',
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedTheme = value);
              }
            },
          ),
          const Divider(height: 28, color: AppColors.cardBorderLight),
          _buildSwitchRow(
            icon: Icons.bookmark_border_rounded,
            title: 'Auto-save investigations',
            subtitle: 'Save investigation results to recent activity.',
            value: _autoSave,
            onChanged: (value) {
              setState(() => _autoSave = value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotifications() {
    return _buildCard(
      child: Column(
        children: [
          _buildSwitchRow(
            icon: Icons.notifications_active_outlined,
            title: 'Push notifications',
            subtitle: 'Receive important platform updates.',
            value: _notifications,
            onChanged: (value) {
              setState(() => _notifications = value);
            },
          ),
          const Divider(height: 28, color: AppColors.cardBorderLight),
          _buildSwitchRow(
            icon: Icons.email_outlined,
            title: 'Email alerts',
            subtitle: 'Receive investigation summaries via email.',
            value: _emailAlerts,
            onChanged: (value) {
              setState(() => _emailAlerts = value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return _buildCard(
      child: Column(
        children: [
          _buildInfoRow('Application', 'Tathya'),
          const Divider(height: 24, color: AppColors.cardBorderLight),
          _buildInfoRow('Version', '1.0.0 — Hackathon Build'),
          const Divider(height: 24, color: AppColors.cardBorderLight),
          _buildInfoRow('Intelligence Engines', '3 Active Modules'),
          const Divider(height: 24, color: AppColors.cardBorderLight),
          _buildInfoRow('Frontend', 'Flutter Web'),
          const Divider(height: 24, color: AppColors.cardBorderLight),
          _buildInfoRow('Backend', 'Integration Pending'),
        ],
      ),
    );
  }

  Widget _buildDropdownRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.mossGreen, size: 21),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.titleSmall),
              Text(subtitle, style: AppTypography.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 12),
        DropdownButton<String>(
          value: value,
          underline: const SizedBox(),
          borderRadius: BorderRadius.circular(12),
          items: options
              .map(
                (option) => DropdownMenuItem(
              value: option,
              child: Text(
                option,
                style: AppTypography.bodySmall,
              ),
            ),
          )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSwitchRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.mossGreen, size: 21),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.titleSmall),
              const SizedBox(height: 3),
              Text(subtitle, style: AppTypography.bodySmall),
            ],
          ),
        ),
        Switch.adaptive(
          value: value,
          activeTrackColor: AppColors.mossGreen,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodyMedium),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.darkGreen,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceBeigeLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.textDarkMuted,
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorderLight),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}