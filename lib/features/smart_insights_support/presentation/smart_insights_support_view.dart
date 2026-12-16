// lib/features/smart_insights_support/presentation/smart_insights_support_view.dart
import 'package:flutter/material.dart';
import '../../../core/ledger/vimand_models.dart';
import '../../../core/theme/vimand_theme.dart';
import '../../credit_bnpl/presentation/phase_four_models.dart';

class SmartInsightsAndSupportView extends StatefulWidget {
  final List<VimandLedgerEntry> ledger;
  final List<VimandSupportTicket> tickets;
  final ValueChanged<VimandSupportTicket> onCreateTicket;

  const SmartInsightsAndSupportView({
    super.key,
    required this.ledger,
    required this.tickets,
    required this.onCreateTicket,
  });

  @override
  State<SmartInsightsAndSupportView> createState() =>
      _SmartInsightsAndSupportViewState();
}

class _SmartInsightsAndSupportViewState
    extends State<SmartInsightsAndSupportView> {
  late String _selectedTrackingCode;
  final _subjectCtrl = TextEditingController(text: 'بررسی وضعیت تراکنش');
  final _messageCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedTrackingCode = widget.ledger.isNotEmpty
        ? widget.ledger.first.trackingCode
        : 'VMD-904812';
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  double get _totalDebit => widget.ledger
      .where((e) => !e.isCredit)
      .fold<double>(0, (s, e) => s + e.amount);

  double get _totalCredit => widget.ledger
      .where((e) => e.isCredit)
      .fold<double>(0, (s, e) => s + e.amount);

  int get _loyaltyPoints => (_totalDebit / 100000).round().clamp(150, 999999);

  double get _cashbackIrr => (_totalDebit * 0.01);

  Map<String, double> get _spendByModule {
    final map = <String, double>{};
    for (final e in widget.ledger.where((item) => !item.isCredit)) {
      map[e.module] = (map[e.module] ?? 0) + e.amount;
    }
    return map;
  }

  void _submitTicket() {
    final msg = _messageCtrl.text.trim();
    if (msg.isEmpty) return;
    widget.onCreateTicket(
      VimandSupportTicket(
        id: 'tkt_${DateTime.now().microsecondsSinceEpoch}',
        trackingCode: _selectedTrackingCode,
        subject: _subjectCtrl.text.trim().isEmpty
            ? 'درخواست پشتیبانی تراکنش'
            : _subjectCtrl.text.trim(),
        message: msg,
      ),
    );
    _messageCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تیکت مرتبط با کد $_selectedTrackingCode ثبت شد.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spendMap = _spendByModule;
    final highOutflowWarning = _totalDebit > _totalCredit && _totalCredit > 0;
    final currentDropdownValue =
        widget.ledger.any((e) => e.trackingCode == _selectedTrackingCode)
        ? _selectedTrackingCode
        : (widget.ledger.isNotEmpty
              ? widget.ledger.first.trackingCode
              : 'VMD-904812');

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
                  'باشگاه مشتریان و کش‌بک ویمند',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _statBox(
                        'امتیاز وفاداری',
                        '$_loyaltyPoints امتیاز',
                        VimandTheme.accentAmber,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _statBox(
                        'کش‌بک برآوردی (۱٪)',
                        '${_cashbackIrr.round()} ریال',
                        VimandTheme.accentEmerald,
                      ),
                    ),
                  ],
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تحلیل هوشمند و هشدار رفتاری',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        (highOutflowWarning
                                ? VimandTheme.accentRose
                                : VimandTheme.accentEmerald)
                            .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        highOutflowWarning
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle_outline,
                        color: highOutflowWarning
                            ? VimandTheme.accentRose
                            : VimandTheme.accentEmerald,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          highOutflowWarning
                              ? 'هشدار رفتاری: مجموع برداشت‌ها (${_totalDebit.round()} ریال) از واریزی‌ها (${_totalCredit.round()} ریال) بیشتر است.'
                              : 'وضعیت جریان نقدی متعادل است؛ مجموع واریزها پوشش‌دهنده هزینه‌هاست.',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ...spendMap.entries.map((entry) {
                  final ratio = _totalDebit > 0
                      ? (entry.value / _totalDebit)
                      : 0.0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'ماژول ${entry.key}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            const Spacer(),
                            Text(
                              '${entry.value.round()} ریال (${(ratio * 100).toStringAsFixed(0)}٪)',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(value: ratio.clamp(0.0, 1.0)),
                      ],
                    ),
                  );
                }),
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
                  'پشتیبانی و تیکتینگ متصل به تراکنش',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: currentDropdownValue,
                  decoration: const InputDecoration(
                    labelText: 'انتخاب تراکنش از دفتر کل (کد پیگیری)',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.ledger
                      .map(
                        (e) => DropdownMenuItem<String>(
                          value: e.trackingCode,
                          child: Text('${e.trackingCode} · ${e.title}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedTrackingCode = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _subjectCtrl,
                  decoration: const InputDecoration(
                    labelText: 'موضوع تیکت',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _messageCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'شرح درخواست یا مغایرت تراکنش',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _submitTicket,
                  child: const Text('ثبت تیکت متصل به تراکنش'),
                ),
                const SizedBox(height: 14),
                ...widget.tickets.map(
                  (t) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.confirmation_number),
                    title: Text(
                      '${t.subject} (${t.trackingCode})',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      t.message,
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Text(
                      t.status,
                      style: const TextStyle(
                        fontSize: 12,
                        color: VimandTheme.accentCyan,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statBox(String title, String value, Color accent) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
