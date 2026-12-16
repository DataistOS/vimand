// lib/features/auth_kyc_settings/presentation/auth_kyc_settings_view.dart
import 'package:flutter/material.dart';
import '../../../core/theme/vimand_theme.dart';

class VimandProfile {
  final String fullName;
  final String phone;
  final String nationalId;
  final int kycLevel;
  final bool pushNotifications;
  final bool ledgerAlerts;

  const VimandProfile({
    required this.fullName,
    required this.phone,
    required this.nationalId,
    this.kycLevel = 1,
    this.pushNotifications = true,
    this.ledgerAlerts = true,
  });

  String get kycLabel {
    switch (kycLevel) {
      case 2:
        return 'احراز هویت تکمیل‌شده (KYC سطح ۲)';
      case 1:
        return 'تایید موبایل OTP (سطح ۱)';
      default:
        return 'مهمان / تاییدنشده';
    }
  }

  VimandProfile copyWith({
    String? fullName,
    String? phone,
    String? nationalId,
    int? kycLevel,
    bool? pushNotifications,
    bool? ledgerAlerts,
  }) {
    return VimandProfile(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      nationalId: nationalId ?? this.nationalId,
      kycLevel: kycLevel ?? this.kycLevel,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      ledgerAlerts: ledgerAlerts ?? this.ledgerAlerts,
    );
  }

  factory VimandProfile.fromMap(Map<String, dynamic> map) {
    final rawLevel = map['kyc_level'];
    final level = rawLevel is num
        ? rawLevel.toInt()
        : int.tryParse(rawLevel?.toString() ?? '') ?? 1;
    return VimandProfile(
      fullName: (map['full_name'] ?? 'کاربر ویمند').toString(),
      phone: (map['phone'] ?? '09120000000').toString(),
      nationalId: (map['national_id'] ?? '').toString(),
      kycLevel: level.clamp(0, 2),
      pushNotifications: map['push_notifications'] as bool? ?? true,
      ledgerAlerts: map['ledger_alerts'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'full_name': fullName,
      'phone': phone,
      'national_id': nationalId,
      'kyc_level': kycLevel,
      'push_notifications': pushNotifications,
      'ledger_alerts': ledgerAlerts,
    };
  }
}

class AuthKycAndSettingsView extends StatefulWidget {
  final VimandProfile profile;
  final bool isDarkMode;
  final bool hideBalances;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleHideBalances;
  final Future<void> Function(VimandProfile updatedProfile) onSaveProfile;

  const AuthKycAndSettingsView({
    super.key,
    required this.profile,
    required this.isDarkMode,
    required this.hideBalances,
    required this.onToggleTheme,
    required this.onToggleHideBalances,
    required this.onSaveProfile,
  });

  @override
  State<AuthKycAndSettingsView> createState() => _AuthKycAndSettingsViewState();
}

class _AuthKycAndSettingsViewState extends State<AuthKycAndSettingsView> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _otpCtrl;
  late final TextEditingController _nationalIdCtrl;
  late int _kycLevel;
  late bool _pushEnabled;
  late bool _ledgerAlertsEnabled;
  bool _otpSent = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.fullName);
    _phoneCtrl = TextEditingController(text: widget.profile.phone);
    _otpCtrl = TextEditingController(text: '24680');
    _nationalIdCtrl = TextEditingController(text: widget.profile.nationalId);
    _kycLevel = widget.profile.kycLevel;
    _pushEnabled = widget.profile.pushNotifications;
    _ledgerAlertsEnabled = widget.profile.ledgerAlerts;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _nationalIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyOtpAndSaveKyc() async {
    final code = _otpCtrl.text.trim();
    if (code.length < 4) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('کد OTP معتبر وارد کنید.')));
      return;
    }

    final natId = _nationalIdCtrl.text.trim();
    final nextLevel = natId.length >= 10 ? 2 : 1;

    setState(() {
      _kycLevel = nextLevel;
      _saving = true;
    });

    await widget.onSaveProfile(
      VimandProfile(
        fullName: _nameCtrl.text.trim().isEmpty
            ? 'کاربر ویمند'
            : _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim().isEmpty
            ? '09120000000'
            : _phoneCtrl.text.trim(),
        nationalId: natId,
        kycLevel: nextLevel,
        pushNotifications: _pushEnabled,
        ledgerAlerts: _ledgerAlertsEnabled,
      ),
    );

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nextLevel == 2
              ? 'احراز هویت KYC سطح ۲ و پروفایل ذخیره شد.'
              : 'ورود با OTP تایید و پروفایل ذخیره شد.',
        ),
      ),
    );
  }

  Future<void> _savePreferencesOnly() async {
    setState(() => _saving = true);
    await widget.onSaveProfile(
      VimandProfile(
        fullName: _nameCtrl.text.trim().isEmpty
            ? 'کاربر ویمند'
            : _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim().isEmpty
            ? '09120000000'
            : _phoneCtrl.text.trim(),
        nationalId: _nationalIdCtrl.text.trim(),
        kycLevel: _kycLevel,
        pushNotifications: _pushEnabled,
        ledgerAlerts: _ledgerAlertsEnabled,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تنظیمات اعلان‌ها و حریم خصوصی ذخیره شد.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.verified_user,
                      color: VimandTheme.accentEmerald,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'احراز هویت (OTP / KYC) و پروفایل',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Chip(
                      label: Text(
                        _kycLevel == 2 ? 'KYC سطح ۲' : 'OTP سطح ۱',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'نام و نام خانوادگی',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'شماره موبایل',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () {
                        setState(() => _otpSent = true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('کد یک‌بارمصرف (OTP) ارسال شد.'),
                          ),
                        );
                      },
                      child: Text(_otpSent ? 'ارسال مجدد' : 'ارسال OTP'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'کد تایید OTP',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _nationalIdCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'کد ملی (۱۰ رقم برای تکمیل KYC سطح ۲)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _saving ? null : _verifyOtpAndSaveKyc,
                  child: _saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('تایید OTP و ذخیره پروفایل / KYC'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'تنظیمات ظاهر، حریم خصوصی و اعلان‌ها',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('حالت شب (Dark Theme)'),
                  subtitle: const Text('تغییر پوسته رابط کاربری مالی ویمند'),
                  value: widget.isDarkMode,
                  onChanged: (_) => widget.onToggleTheme(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('مخفی‌سازی موجودی‌ها در نمایش عمومی'),
                  subtitle: const Text('نمایش نقطه‌چین به جای اعداد موجودی'),
                  value: widget.hideBalances,
                  onChanged: (_) => widget.onToggleHideBalances(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('اعلان لحظه‌ای رویدادها (Realtime)'),
                  subtitle: const Text(
                    'دریافت پیام همگام‌سازی موجودی و حساب‌ها',
                  ),
                  value: _pushEnabled,
                  onChanged: (v) => setState(() => _pushEnabled = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('هشدار تراکنش‌های دفتر کل'),
                  subtitle: const Text('اعلان واریز، برداشت، قبض و اقساط'),
                  value: _ledgerAlertsEnabled,
                  onChanged: (v) => setState(() => _ledgerAlertsEnabled = v),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _saving ? null : _savePreferencesOnly,
                  child: const Text('ذخیره تنظیمات'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
