// lib/features/credit_bnpl/presentation/credit_bnpl_view.dart
import 'package:flutter/material.dart';
import '../../../core/theme/vimand_theme.dart';
import 'phase_four_models.dart';

class CreditAndBnplView extends StatefulWidget {
  final double walletBalanceIrr;
  final bool hideBalances;
  final List<VimandVirtualCard> cards;
  final ValueChanged<VimandVirtualCard> onIssueCard;
  final void Function(String cardId, {double? newLimitIrr, bool? toggleFreeze})
  onUpdateCard;
  final Future<void> Function(String title, double installmentAmountIrr)
  onPayInstallment;

  const CreditAndBnplView({
    super.key,
    required this.walletBalanceIrr,
    required this.hideBalances,
    required this.cards,
    required this.onIssueCard,
    required this.onUpdateCard,
    required this.onPayInstallment,
  });

  @override
  State<CreditAndBnplView> createState() => _CreditAndBnplViewState();
}

class _CreditAndBnplViewState extends State<CreditAndBnplView> {
  final _principalCtrl = TextEditingController(text: '12000000');
  final _planTitleCtrl = TextEditingController(text: 'خرید اقساطی تجهیزات');
  int _months = 6;

  @override
  void dispose() {
    _principalCtrl.dispose();
    _planTitleCtrl.dispose();
    super.dispose();
  }

  double get _creditLineIrr =>
      (widget.walletBalanceIrr * 1.5).clamp(10000000, 500000000);

  BnplInstallmentPlan get _currentPlan {
    final p =
        double.tryParse(_principalCtrl.text.replaceAll(',', '').trim()) ?? 0;
    return BnplInstallmentPlan(
      title: _planTitleCtrl.text.trim().isEmpty
          ? 'طرح اعتبار BNPL'
          : _planTitleCtrl.text.trim(),
      principalIrr: p,
      months: _months,
    );
  }

  void _openNewCardDialog() {
    final labelCtrl = TextEditingController(text: 'کارت خرید آنلاین');
    final limitCtrl = TextEditingController(text: '10000000');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'صدور کارت مجازی جدید',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: labelCtrl,
              decoration: const InputDecoration(
                labelText: 'عنوان کارت مجازی',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: limitCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'سقف خرید (ریال)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                final lim =
                    double.tryParse(
                      limitCtrl.text.replaceAll(',', '').trim(),
                    ) ??
                    5000000;
                final suffix = (1000 + DateTime.now().millisecond % 8999)
                    .toString();
                widget.onIssueCard(
                  VimandVirtualCard(
                    id: 'vcard_${DateTime.now().microsecondsSinceEpoch}',
                    label: labelCtrl.text.trim().isEmpty
                        ? 'کارت مجازی'
                        : labelCtrl.text.trim(),
                    maskedPan: '6219-8610-****-$suffix',
                    spendingLimitIrr: lim > 0 ? lim : 5000000,
                  ),
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('صدور آنی کارت مجازی'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = _currentPlan;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'خط اعتبار محاسبه‌شده (Credit Engine)',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.hideBalances
                      ? '•••••••• ریال'
                      : '${_creditLineIrr.round()} ریال',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'محاسبه بر اساس موجودی فعال و سطح حساب در ویمند',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Text(
              'کارت‌های مجازی',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            FilledButton.tonalIcon(
              onPressed: _openNewCardDialog,
              icon: const Icon(Icons.add_card, size: 18),
              label: const Text('کارت جدید'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...widget.cards.map((card) {
          final ratio = card.spendingLimitIrr > 0
              ? (card.spentIrr / card.spendingLimitIrr).clamp(0.0, 1.0)
              : 0.0;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        card.isFrozen ? Icons.ac_unit : Icons.credit_card,
                        color: card.isFrozen
                            ? VimandTheme.accentCyan
                            : VimandTheme.accentEmerald,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        card.label,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        card.maskedPan,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: ratio, minHeight: 6),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        widget.hideBalances
                            ? 'سقف: ••••••'
                            : 'سقف: ${card.spendingLimitIrr.round()} ریال',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const Spacer(),
                      Text(
                        card.isFrozen ? 'وضعیت: فریز شده' : 'وضعیت: فعال',
                        style: TextStyle(
                          fontSize: 12,
                          color: card.isFrozen
                              ? VimandTheme.accentCyan
                              : VimandTheme.accentEmerald,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => widget.onUpdateCard(
                          card.id,
                          toggleFreeze: !card.isFrozen,
                        ),
                        child: Text(card.isFrozen ? 'رفع فریز' : 'فریز کارت'),
                      ),
                      const SizedBox(width: 6),
                      OutlinedButton(
                        onPressed: () => widget.onUpdateCard(
                          card.id,
                          newLimitIrr: card.spendingLimitIrr + 2000000,
                        ),
                        child: const Text('+۲ میلیون سقف'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'موتور اقساط BNPL و جدول بازپرداخت',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _planTitleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'عنوان خرید اقساطی',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _principalCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'اصل مبلغ خرید (ریال)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('تعداد اقساط ماهانه:'),
                    const Spacer(),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 3, label: Text('۳ ماهه')),
                        ButtonSegment(value: 6, label: Text('۶ ماهه')),
                        ButtonSegment(value: 12, label: Text('۱۲ ماهه')),
                      ],
                      selected: {_months},
                      onSelectionChanged: (s) =>
                          setState(() => _months = s.first),
                    ),
                  ],
                ),
                const Divider(height: 22),
                _kv(
                  'مبلغ هر قسط ماهانه',
                  '${plan.monthlyInstallmentIrr.round()} ریال',
                ),
                _kv(
                  'کل بازپرداخت (با کارمزد ۱.۵٪ ماهانه)',
                  '${plan.totalPayableIrr.round()} ریال',
                ),
                const SizedBox(height: 10),
                ...List.generate(plan.months.clamp(1, 6), (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Text(
                          'قسط شماره ${index + 1}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const Spacer(),
                        Text(
                          '${plan.monthlyInstallmentIrr.round()} ریال',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: plan.monthlyInstallmentIrr > 0
                      ? () => widget.onPayInstallment(
                          'قسط BNPL · ${plan.title}',
                          plan.monthlyInstallmentIrr,
                        )
                      : null,
                  child: const Text(
                    'پرداخت قسط اول از کیف پول و ثبت در دفتر کل',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _kv(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          const Spacer(),
          Text(
            val,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
