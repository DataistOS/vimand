import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/ledger/vimand_models.dart';
import '../../../../core/theme/vimand_theme.dart';

enum WalletActionMode {
  topUp,
  withdraw,
  p2pTransfer;

  String get title {
    switch (this) {
      case WalletActionMode.topUp:
        return 'شارژ کیف پول';
      case WalletActionMode.withdraw:
        return 'برداشت از کیف پول';
      case WalletActionMode.p2pTransfer:
        return 'انتقال وجه همتا به همتا (P2P)';
    }
  }

  String get direction => this == WalletActionMode.topUp ? 'credit' : 'debit';

  String get module => this == WalletActionMode.p2pTransfer ? 'p2p' : 'wallet';

  String get submitLabel {
    switch (this) {
      case WalletActionMode.topUp:
        return 'ثبت شارژ و ثبت در دفتر کل';
      case WalletActionMode.withdraw:
        return 'ثبت برداشت و ثبت در دفتر کل';
      case WalletActionMode.p2pTransfer:
        return 'ارسال انتقال و ثبت در دفتر کل';
    }
  }
}

class WalletOperationSheet extends StatefulWidget {
  final WalletActionMode initialMode;
  final double availableBalance;
  final Future<void> Function(
    WalletActionMode mode,
    double amount,
    String? counterparty,
    String note,
  )
  onSubmit;

  const WalletOperationSheet({
    super.key,
    required this.initialMode,
    required this.availableBalance,
    required this.onSubmit,
  });

  @override
  State<WalletOperationSheet> createState() => _WalletOperationSheetState();
}

class _WalletOperationSheetState extends State<WalletOperationSheet> {
  late WalletActionMode _mode;
  final _amountCtrl = TextEditingController(text: '1000000');
  final _targetCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String? _errorText;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _targetCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _setPreset(int amount) {
    _amountCtrl.text = amount.toString();
    setState(() => _errorText = null);
  }

  Future<void> _handleConfirm() async {
    final amount =
        double.tryParse(_amountCtrl.text.replaceAll(',', '').trim()) ?? 0;
    if (amount <= 0) {
      setState(() => _errorText = 'مبلغ باید بزرگ‌تر از صفر باشد.');
      return;
    }

    if (_mode != WalletActionMode.topUp && amount > widget.availableBalance) {
      setState(
        () => _errorText = 'مبلغ درخواستی از موجودی قابل برداشت بیشتر است.',
      );
      return;
    }

    final target = _targetCtrl.text.trim();
    if (_mode == WalletActionMode.p2pTransfer && target.isEmpty) {
      setState(
        () => _errorText =
            'شماره موبایل یا شناسه مقصد برای انتقال P2P الزامی است.',
      );
      return;
    }

    setState(() {
      _errorText = null;
      _submitting = true;
    });

    await widget.onSubmit(
      _mode,
      amount,
      _mode == WalletActionMode.topUp
          ? 'درگاه پرداخت'
          : (target.isEmpty ? 'حساب بانکی مقصد' : target),
      _noteCtrl.text.trim(),
    );

    if (mounted) {
      setState(() => _submitting = false);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _mode.title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SegmentedButton<WalletActionMode>(
            segments: const [
              ButtonSegment(
                value: WalletActionMode.topUp,
                label: Text('شارژ'),
                icon: Icon(Icons.add_circle_outline, size: 18),
              ),
              ButtonSegment(
                value: WalletActionMode.withdraw,
                label: Text('برداشت'),
                icon: Icon(Icons.remove_circle_outline, size: 18),
              ),
              ButtonSegment(
                value: WalletActionMode.p2pTransfer,
                label: Text('P2P'),
                icon: Icon(Icons.swap_horiz, size: 18),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (selection) {
              setState(() {
                _mode = selection.first;
                _errorText = null;
              });
            },
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'مبلغ (ریال)',
              errorText: _errorText,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('۵۰۰,۰۰۰'),
                onPressed: () => _setPreset(500000),
              ),
              ActionChip(
                label: const Text('۱,۰۰۰,۰۰۰'),
                onPressed: () => _setPreset(1000000),
              ),
              ActionChip(
                label: const Text('۵,۰۰۰,۰۰۰'),
                onPressed: () => _setPreset(5000000),
              ),
            ],
          ),
          if (_mode != WalletActionMode.topUp) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _targetCtrl,
              decoration: InputDecoration(
                labelText: _mode == WalletActionMode.p2pTransfer
                    ? 'شماره موبایل یا شناسه مقصد'
                    : 'شماره شبا یا کارت مقصد (اختیاری)',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            decoration: const InputDecoration(
              labelText: 'بابت / توضیح (اختیاری)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _submitting ? null : _handleConfirm,
            child: _submitting
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_mode.submitLabel),
          ),
        ],
      ),
    );
  }
}

class TransactionReceiptSheet extends StatelessWidget {
  final VimandLedgerEntry entry;

  const TransactionReceiptSheet({super.key, required this.entry});

  void _copyTracking(BuildContext context) {
    Clipboard.setData(ClipboardData(text: entry.trackingCode));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('کد پیگیری ${entry.trackingCode} کپی شد.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = entry.isCredit
        ? VimandTheme.accentEmerald
        : VimandTheme.accentRose;
    final unit = entry.currency == 'IRR' ? 'ریال' : entry.currency;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.verified_outlined, color: color),
              const SizedBox(width: 8),
              const Text(
                'رسید تراکنش دفتر کل',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _copyTracking(context),
                icon: const Icon(Icons.copy, size: 16),
                label: Text(entry.trackingCode),
              ),
            ],
          ),
          const Divider(height: 20),
          _row('عنوان', entry.title),
          _row('مبلغ', '${entry.amount.round()} $unit'),
          _row('موجودی پس از تراکنش', '${entry.balanceAfter.round()} $unit'),
          _row('ماژول', entry.module),
          _row('وضعیت', entry.status),
          if (entry.counterparty != null && entry.counterparty!.isNotEmpty)
            _row('طرف حساب', entry.counterparty!),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('بستن رسید'),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(k, style: const TextStyle(color: Colors.grey)),
          const Spacer(),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
