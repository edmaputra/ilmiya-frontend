import 'package:flutter/material.dart';
import 'package:kite_ui/kite_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/password_policy.dart';

class IamPasswordPolicyTab extends StatefulWidget {
  final PasswordPolicyResponse? policy;
  final bool canEdit;
  final bool isSaving;
  final Future<void> Function(UpdatePasswordPolicyRequest req) onSave;

  const IamPasswordPolicyTab({
    super.key,
    required this.policy,
    required this.canEdit,
    required this.isSaving,
    required this.onSave,
  });

  @override
  State<IamPasswordPolicyTab> createState() => _IamPasswordPolicyTabState();
}

class _IamPasswordPolicyTabState extends State<IamPasswordPolicyTab> {
  late int _minLength;
  late bool _requireUppercase;
  late bool _requireLowercase;
  late bool _requireNumbers;
  late bool _requireSpecialCharacters;
  late int _expiryDays;
  late int _maxFailedAttempts;
  late int _lockoutDurationMinutes;
  late int _preventReuse;
  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    _syncFromPolicy(widget.policy);
  }

  @override
  void didUpdateWidget(covariant IamPasswordPolicyTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.policy != oldWidget.policy && !_isDirty) {
      _syncFromPolicy(widget.policy);
    }
  }

  void _syncFromPolicy(PasswordPolicyResponse? policy) {
    final p = policy ?? PasswordPolicyResponse.defaultPolicy();
    _minLength = p.minLength.clamp(6, 32);
    _requireUppercase = p.requireUppercase;
    _requireLowercase = p.requireLowercase;
    _requireNumbers = p.requireNumbers;
    _requireSpecialCharacters = p.requireSpecialCharacters;
    _expiryDays = p.expiryDays;
    _maxFailedAttempts = p.maxFailedAttempts.clamp(1, 20);
    _lockoutDurationMinutes = p.lockoutDurationMinutes.clamp(1, 1440);
    _preventReuse = p.preventReuse.clamp(0, 24);
    _isDirty = false;
  }

  void _markDirty(VoidCallback fn) {
    if (!widget.canEdit) return;
    setState(() {
      fn();
      _isDirty = true;
    });
  }

  String _computeStrengthLabel() {
    int score = 0;
    if (_minLength >= 12) {
      score += 2;
    } else if (_minLength >= 8) {
      score += 1;
    }
    if (_requireUppercase) score++;
    if (_requireLowercase) score++;
    if (_requireNumbers) score++;
    if (_requireSpecialCharacters) score++;
    if (_expiryDays > 0 && _expiryDays <= 90) score++;
    if (_maxFailedAttempts <= 5) score++;

    if (score >= 7) return 'Enterprise Strong';
    if (score >= 4) return 'Balanced Standard';
    return 'Basic';
  }

  Future<void> _handleSave() async {
    if (!widget.canEdit || widget.isSaving) return;
    final req = UpdatePasswordPolicyRequest(
      minLength: _minLength,
      requireUppercase: _requireUppercase,
      requireLowercase: _requireLowercase,
      requireNumbers: _requireNumbers,
      requireSpecialCharacters: _requireSpecialCharacters,
      expiryDays: _expiryDays,
      maxFailedAttempts: _maxFailedAttempts,
      lockoutDurationMinutes: _lockoutDurationMinutes,
      preventReuse: _preventReuse,
    );
    await widget.onSave(req);
    if (mounted) {
      setState(() => _isDirty = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = KiteColors.of(context);
    final t = KiteText.of(context);
    final strength = _computeStrengthLabel();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (!widget.canEdit)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.lock, size: 16, color: Colors.amber.shade800),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Read-only mode: You need tenant:password-policy:write permission to modify these security rules.',
                    style: t.small.copyWith(color: Colors.amber.shade900),
                  ),
                ),
              ],
            ),
          ),

        // Header & Action Bar
        KiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (ctx, constraints) {
                  final isCompact = constraints.maxWidth < 540;
                  final info = Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.forestSage.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          LucideIcons.keyRound,
                          color: AppColors.forestSage,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'Tenant Password Policy',
                                  style: t.large
                                      .copyWith(fontWeight: FontWeight.bold),
                                ),
                                KiteBadge(
                                  strength,
                                  tone: strength == 'Enterprise Strong'
                                      ? KiteTone.success
                                      : (strength == 'Balanced Standard'
                                          ? KiteTone.info
                                          : KiteTone.warning),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Configure credential complexity, rotation, and brute-force lockout safeguards for this tenant.',
                              style: t.muted.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );

                  final actions = Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (widget.canEdit && _isDirty)
                        OutlinedButton.icon(
                          onPressed: widget.isSaving
                              ? null
                              : () => setState(
                                  () => _syncFromPolicy(widget.policy)),
                          icon: const Icon(LucideIcons.rotateCcw, size: 15),
                          label: const Text('Discard'),
                        ),
                      if (widget.canEdit)
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.forestSage,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: widget.isSaving ? null : _handleSave,
                          icon: widget.isSaving
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(LucideIcons.save, size: 15),
                          label: Text(
                              widget.isSaving ? 'Saving...' : 'Save Policy'),
                        ),
                    ],
                  );

                  if (isCompact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        info,
                        const SizedBox(height: 12),
                        Align(alignment: Alignment.centerRight, child: actions),
                      ],
                    );
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: info),
                      const SizedBox(width: 12),
                      actions,
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Grid / Responsive Layout for Policy Sections
        LayoutBuilder(
          builder: (ctx, constraints) {
            final isTwoCols = constraints.maxWidth >= 820;

            final complexityCard = KiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(LucideIcons.shieldCheck,
                          size: 18, color: AppColors.forestSage),
                      const SizedBox(width: 8),
                      Text(
                        'Complexity & Length',
                        style: t.h4.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Divider(height: 24, color: c.border),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Minimum Password Length',
                          style: t.small.copyWith(fontWeight: FontWeight.w600)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.forestSage.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$_minLength characters',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: AppColors.forestSage,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _minLength.toDouble(),
                    min: 6,
                    max: 32,
                    divisions: 26,
                    activeColor: AppColors.forestSage,
                    onChanged: widget.canEdit
                        ? (val) => _markDirty(() => _minLength = val.round())
                        : null,
                  ),
                  const SizedBox(height: 8),
                  _buildSwitchRow(
                    title: 'Require Uppercase Letters (A–Z)',
                    subtitle: 'At least one capital character',
                    value: _requireUppercase,
                    onChanged: (v) => _markDirty(() => _requireUppercase = v),
                  ),
                  _buildSwitchRow(
                    title: 'Require Lowercase Letters (a–z)',
                    subtitle: 'At least one lowercase character',
                    value: _requireLowercase,
                    onChanged: (v) => _markDirty(() => _requireLowercase = v),
                  ),
                  _buildSwitchRow(
                    title: 'Require Numeric Digits (0–9)',
                    subtitle: 'At least one number',
                    value: _requireNumbers,
                    onChanged: (v) => _markDirty(() => _requireNumbers = v),
                  ),
                  _buildSwitchRow(
                    title: 'Require Special Characters (!@#\$%)',
                    subtitle: 'At least one non-alphanumeric symbol',
                    value: _requireSpecialCharacters,
                    onChanged: (v) =>
                        _markDirty(() => _requireSpecialCharacters = v),
                  ),
                ],
              ),
            );

            final lockoutAndRotationCard = KiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(LucideIcons.timerReset,
                          size: 18, color: AppColors.forestSage),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Expiration & Lockout Protection',
                          style: t.h4.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 24, color: c.border),
                  Text('Password Expiration Cycle',
                      style: t.small.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    'Force users to rotate passwords after a set number of days.',
                    style: t.muted.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [0, 30, 60, 90, 180, 365].map((days) {
                      final selected = _expiryDays == days;
                      return ChoiceChip(
                        label: Text(days == 0 ? 'Never' : '$days days',
                            style: const TextStyle(fontSize: 11)),
                        selected: selected,
                        selectedColor: AppColors.warmSand,
                        onSelected: widget.canEdit
                            ? (val) {
                                if (val) _markDirty(() => _expiryDays = days);
                              }
                            : null,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text('Password History (Prevent Reuse)',
                      style: t.small.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    'Block reusing the last N passwords.',
                    style: t.muted.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [0, 1, 3, 5, 10].map((count) {
                      final selected = _preventReuse == count;
                      return ChoiceChip(
                        label: Text(count == 0 ? 'Off' : 'Last $count',
                            style: const TextStyle(fontSize: 11)),
                        selected: selected,
                        selectedColor: AppColors.warmSand,
                        onSelected: widget.canEdit
                            ? (val) {
                                if (val) {
                                  _markDirty(() => _preventReuse = count);
                                }
                              }
                            : null,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Max Failed Login Attempts',
                          style: t.small.copyWith(fontWeight: FontWeight.w600)),
                      Text(
                        '$_maxFailedAttempts attempts',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: AppColors.forestSage),
                      ),
                    ],
                  ),
                  Slider(
                    value: _maxFailedAttempts.toDouble(),
                    min: 3,
                    max: 15,
                    divisions: 12,
                    activeColor: AppColors.forestSage,
                    onChanged: widget.canEdit
                        ? (val) =>
                            _markDirty(() => _maxFailedAttempts = val.round())
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Text('Account Lockout Duration',
                      style: t.small.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [5, 15, 30, 60].map((mins) {
                      final selected = _lockoutDurationMinutes == mins;
                      return ChoiceChip(
                        label: Text('$mins mins',
                            style: const TextStyle(fontSize: 11)),
                        selected: selected,
                        selectedColor: AppColors.warmSand,
                        onSelected: widget.canEdit
                            ? (val) {
                                if (val) {
                                  _markDirty(
                                      () => _lockoutDurationMinutes = mins);
                                }
                              }
                            : null,
                      );
                    }).toList(),
                  ),
                ],
              ),
            );

            if (isTwoCols) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: complexityCard),
                  const SizedBox(width: 16),
                  Expanded(child: lockoutAndRotationCard),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                complexityCard,
                const SizedBox(height: 16),
                lockoutAndRotationCard,
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildSwitchRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final t = KiteText.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: t.small.copyWith(fontWeight: FontWeight.w600)),
                Text(subtitle, style: t.muted.copyWith(fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            activeColor: AppColors.forestSage,
            value: value,
            onChanged: widget.canEdit ? onChanged : null,
          ),
        ],
      ),
    );
  }
}
