import 'package:flutter/material.dart';
import '../../../core/ledger/vimand_models.dart';
import '../../../core/theme/vimand_theme.dart';

class WealthAndPotsView extends StatelessWidget {
  final List<VimandAccount> accounts;
  final double goldGramPriceIrr;
  final double usdtPriceIrr;
  final bool hideBalances;
  final Future<void> Function({
    String? existingPotId,
    required String title,
    required double targetAmount,
    required double depositIrr,
  })
  onSavePot;

  const WealthAndPotsView({
    super.key,
    required this.accounts,
    this.goldGramPriceIrr = 46800000,
    this.usdtPriceIrr = 715000,
    required this.hideBalances,
    required this.onSavePot,
  });

  double _accountIrrValue(VimandAccount acc) {
    switch (acc.accountType) {
      case VimandAccountType.gold:
        return acc.balance * goldGramPriceIrr;
      case VimandAccountType.crypto:
        return acc.balance * usdtPriceIrr;
      case VimandAccountType.wallet:
      case VimandAccountType.savingPot:
      case VimandAccountType.creditLine:
        return acc.balance;
    }
  }

  void _openPotDialog(BuildContext context, {VimandAccount? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final targetCtrl = TextEditingController(
      text: (existing?.targetAmount ?? 30000000).round().toString(),
    );
    final depositCtrl = TextEditingController(text: '2000000');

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
            Text(
              existing == null
                  ? 'ایجاد صندوق پس‌انداز هدف‌مند'
                  : 'واریز به صندوق «${existing.title}»',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (existing == null) ...[
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'نام هدف (مثلاً خرید تجهیزات یا ذخیره اضطراری)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'مبلغ هدف (ریال)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: depositCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'مبلغ واریز اولیه از کیف پول (ریال)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () async {
                final title = existing?.title ?? titleCtrl.text.trim();
                if (title.isEmpty) return;
                final target = double.tryParse(targetCtrl.text.trim()) ?? 0;
                final deposit = double.tryParse(depositCtrl.text.trim()) ?? 0;
                await onSavePot(
                  existingPotId: existing?.id,
                  title: title,
                  targetAmount: target,
                  depositIrr: deposit,
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('ثبت در صندوق و دفتر کل'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalNetWorthIrr = accounts.fold<double>(
      0,
      (sum, acc) => sum + _accountIrrValue(acc),
    );

    final savingPots = accounts
        .where((a) => a.accountType == VimandAccountType.savingPot)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'خالص دارایی تجمیع‌شده (Net Worth)',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 6),
                Text(
                  hideBalances
                      ? '•••••••• ریال'
                      : '${totalNetWorthIrr.round()} ریال',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'توزیع سبد دارایی',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                ...accounts.map((acc) {
                  final val = _accountIrrValue(acc);
                  final ratio = totalNetWorthIrr > 0
                      ? (val / totalNetWorthIrr)
                      : 0.0;
                  final pct = (ratio * 100).toStringAsFixed(1);
                  final color = switch (acc.accountType) {
                    VimandAccountType.wallet => VimandTheme.accentEmerald,
                    VimandAccountType.savingPot => const Color(0xFFA855F7),
                    VimandAccountType.gold => VimandTheme.accentAmber,
                    VimandAccountType.crypto => VimandTheme.accentCyan,
                    VimandAccountType.creditLine => VimandTheme.accentRose,
                  };

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              acc.title,
                              style: const TextStyle(fontSize: 13),
                            ),
                            const Spacer(),
                            Text(
                              hideBalances
                                  ? '$pct%'
                                  : '$pct% · ${val.round()} ریال',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: ratio.clamp(0.0, 1.0),
                          color: color,
                          minHeight: 7,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Text(
              'صندوق‌های پس‌انداز و هدف‌گذاری',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            FilledButton.tonalIcon(
              onPressed: () => _openPotDialog(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('هدف جدید'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...savingPots.map((pot) {
          final pct = (pot.goalProgress * 100).round();
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        pot.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => _openPotDialog(context, existing: pot),
                        child: const Text('واریز به هدف'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: pot.goalProgress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        hideBalances
                            ? '••••••'
                            : 'پس‌انداز: ${pot.balance.round()} ریال',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const Spacer(),
                      Text(
                        'هدف: ${(pot.targetAmount ?? 0).round()} ریال ($pct%)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
