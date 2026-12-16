import 'package:flutter/material.dart';
import '../../../core/ledger/vimand_models.dart';
import '../../../core/theme/vimand_theme.dart';

class InvestGoldCryptoView extends StatefulWidget {
  final VimandAccount walletAccount;
  final VimandAccount goldAccount;
  final VimandAccount cryptoAccount;
  final double goldGramPriceIrr;
  final double usdtPriceIrr;
  final bool hideBalances;
  final Future<void> Function({
    required VimandAccountType assetType,
    required bool isBuy,
    required double irrAmount,
    required double unitPriceIrr,
  })
  onTrade;

  const InvestGoldCryptoView({
    super.key,
    required this.walletAccount,
    required this.goldAccount,
    required this.cryptoAccount,
    this.goldGramPriceIrr = 46800000,
    this.usdtPriceIrr = 715000,
    required this.hideBalances,
    required this.onTrade,
  });

  @override
  State<InvestGoldCryptoView> createState() => _InvestGoldCryptoViewState();
}

class _InvestGoldCryptoViewState extends State<InvestGoldCryptoView> {
  VimandAccountType _selectedAsset = VimandAccountType.gold;
  bool _isBuy = true;
  final _irrController = TextEditingController(text: '5000000');
  bool _submitting = false;

  @override
  void dispose() {
    _irrController.dispose();
    super.dispose();
  }

  double get _unitPrice => _selectedAsset == VimandAccountType.gold
      ? widget.goldGramPriceIrr
      : widget.usdtPriceIrr;

  double get _enteredIrr =>
      double.tryParse(_irrController.text.replaceAll(',', '').trim()) ?? 0;

  double get _calculatedUnits => _unitPrice > 0 ? _enteredIrr / _unitPrice : 0;

  Future<void> _submitTrade() async {
    if (_enteredIrr <= 0) return;
    setState(() => _submitting = true);
    await widget.onTrade(
      assetType: _selectedAsset,
      isBuy: _isBuy,
      irrAmount: _enteredIrr,
      unitPriceIrr: _unitPrice,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isBuy
              ? 'سفارش خرید ثبت و در دفتر کل اعمال شد.'
              : 'سفارش فروش ثبت و مبلغ به کیف پول واریز شد.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGold = _selectedAsset == VimandAccountType.gold;
    final goldValueIrr = widget.goldAccount.balance * widget.goldGramPriceIrr;
    final cryptoValueIrr = widget.cryptoAccount.balance * widget.usdtPriceIrr;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: _assetSummaryCard(
                title: 'طلای ۱۸ عیار',
                holding: widget.hideBalances
                    ? '••••'
                    : '${widget.goldAccount.balance.toStringAsFixed(3)} گرم',
                irrEquivalent: widget.hideBalances
                    ? '••••••'
                    : '${goldValueIrr.round()} ریال',
                unitPrice: '${widget.goldGramPriceIrr.round()} ریال / گرم',
                accent: VimandTheme.accentAmber,
                selected: isGold,
                onTap: () =>
                    setState(() => _selectedAsset = VimandAccountType.gold),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _assetSummaryCard(
                title: 'تتر (USDT)',
                holding: widget.hideBalances
                    ? '••••'
                    : '${widget.cryptoAccount.balance.toStringAsFixed(2)} USDT',
                irrEquivalent: widget.hideBalances
                    ? '••••••'
                    : '${cryptoValueIrr.round()} ریال',
                unitPrice: '${widget.usdtPriceIrr.round()} ریال / USDT',
                accent: VimandTheme.accentCyan,
                selected: !isGold,
                onTap: () =>
                    setState(() => _selectedAsset = VimandAccountType.crypto),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isGold
                      ? 'ماشین‌حساب خرید و فروش طلا'
                      : 'ماشین‌حساب خرید و فروش رمزارز',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: true,
                      label: Text('خرید آنی'),
                      icon: Icon(Icons.trending_up, size: 18),
                    ),
                    ButtonSegment(
                      value: false,
                      label: Text('فروش آنی'),
                      icon: Icon(Icons.trending_down, size: 18),
                    ),
                  ],
                  selected: {_isBuy},
                  onSelectionChanged: (s) => setState(() => _isBuy = s.first),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _irrController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'مبلغ معامله (ریال)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        (isGold
                                ? VimandTheme.accentAmber
                                : VimandTheme.accentCyan)
                            .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Text('مقدار معادل دارایی:'),
                      const Spacer(),
                      Text(
                        isGold
                            ? '${_calculatedUnits.toStringAsFixed(4)} گرم طلا'
                            : '${_calculatedUnits.toStringAsFixed(2)} USDT',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isBuy
                      ? 'موجودی کیف پول ریالی: ${widget.hideBalances ? '••••••' : '${widget.walletAccount.availableBalance.round()} ریال'}'
                      : 'موجودی قابل فروش: ${widget.hideBalances ? '••••' : (isGold ? '${widget.goldAccount.availableBalance.toStringAsFixed(3)} گرم' : '${widget.cryptoAccount.availableBalance.toStringAsFixed(2)} USDT')}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _submitting ? null : _submitTrade,
                  child: _submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _isBuy
                              ? 'تایید خرید و ثبت در دفتر کل'
                              : 'تایید فروش و واریز به کیف پول',
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _assetSummaryCard({
    required String title,
    required String holding,
    required String irrEquivalent,
    required String unitPrice,
    required Color accent,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? accent : accent.withValues(alpha: 0.25),
            width: selected ? 1.8 : 1,
          ),
          color: accent.withValues(alpha: selected ? 0.12 : 0.05),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              holding,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: accent,
              ),
            ),
            const SizedBox(height: 4),
            Text(irrEquivalent, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            Text(
              unitPrice,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
