import 'package:flutter/material.dart';
import '../../../../core/ledger/vimand_models.dart';
import '../../../../core/theme/vimand_theme.dart';

class WalletBalanceCard extends StatelessWidget {
  final VimandAccount primaryWallet;
  final bool hideBalances;
  final VoidCallback onToggleHide;
  final VoidCallback onTopUp;
  final VoidCallback onTransfer;
  final VoidCallback onCardTransfer;

  const WalletBalanceCard({
    super.key,
    required this.primaryWallet,
    required this.hideBalances,
    required this.onToggleHide,
    required this.onTopUp,
    required this.onTransfer,
    required this.onCardTransfer,
  });

  String _formatAmount(double amount) {
    if (hideBalances) return '••••••••';
    final intVal = amount.round().toString();
    final chars = intVal.split('').reversed.toList();
    final buf = StringBuffer();
    for (var i = 0; i < chars.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(',');
      buf.write(chars[i]);
    }
    return '${buf.toString().split('').reversed.join()} ریال';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF102A26), Color(0xFF131D31)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: VimandTheme.accentEmerald.withValues(alpha: 0.28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                primaryWallet.title,
                style: const TextStyle(
                  color: VimandTheme.textMutedDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onToggleHide,
                icon: Icon(
                  hideBalances ? Icons.visibility_off : Icons.visibility,
                  size: 20,
                  color: VimandTheme.textMutedDark,
                ),
                tooltip: 'نمایش یا مخفی‌سازی موجودی',
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _formatAmount(primaryWallet.availableBalance),
            style: const TextStyle(
              color: VimandTheme.textPrimaryDark,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.add_circle_outline,
                  label: 'شارژ کیف پول',
                  color: VimandTheme.accentEmerald,
                  onTap: onTopUp,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionButton(
                  icon: Icons.swap_horiz,
                  label: 'انتقال P2P',
                  color: VimandTheme.accentCyan,
                  onTap: onTransfer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionButton(
                  icon: Icons.credit_card,
                  label: 'کارت‌به‌کارت',
                  color: VimandTheme.accentAmber,
                  onTap: onCardTransfer,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: VimandTheme.textPrimaryDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
