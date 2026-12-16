// features/business_instruments/presentation/business_instruments_view.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/vimand_theme.dart';
import '../../credit_bnpl/presentation/phase_four_models.dart';

class BusinessAndInstrumentsView extends StatefulWidget {
  final bool hideBalances;
  final List<VimandMerchantInvoice> invoices;
  final List<VimandCreditInstrument> instruments;
  final ValueChanged<VimandMerchantInvoice> onCreateInvoice;
  final Future<void> Function(VimandMerchantInvoice invoice) onSettleInvoice;
  final ValueChanged<VimandCreditInstrument> onIssueInstrument;
  final ValueChanged<String> onSettleInstrument;

  const BusinessAndInstrumentsView({
    super.key,
    required this.hideBalances,
    required this.invoices,
    required this.instruments,
    required this.onCreateInvoice,
    required this.onSettleInvoice,
    required this.onIssueInstrument,
    required this.onSettleInstrument,
  });

  @override
  State<BusinessAndInstrumentsView> createState() =>
      _BusinessAndInstrumentsViewState();
}

class _BusinessAndInstrumentsViewState
    extends State<BusinessAndInstrumentsView> {
  void _openCreateInvoiceSheet() {
    final merchantCtrl = TextEditingController(text: 'فروشگاه دانایست');
    final titleCtrl = TextEditingController(text: 'فاکتور خدمات نرم‌افزاری');
    final amountCtrl = TextEditingController(text: '4500000');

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
              'صدور فاکتور و لینک پرداخت فروشنده',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: merchantCtrl,
              decoration: const InputDecoration(
                labelText: 'نام فروشنده یا کسب‌وکار',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'شرح فاکتور',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'مبلغ فاکتور (ریال)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                final amt =
                    double.tryParse(
                      amountCtrl.text.replaceAll(',', '').trim(),
                    ) ??
                    0;
                if (amt <= 0) return;
                final code =
                    (100000 + DateTime.now().millisecond * 899) % 999999;
                widget.onCreateInvoice(
                  VimandMerchantInvoice(
                    id: 'inv_${DateTime.now().microsecondsSinceEpoch}',
                    merchantName: merchantCtrl.text.trim().isEmpty
                        ? 'فروشنده'
                        : merchantCtrl.text.trim(),
                    title: titleCtrl.text.trim().isEmpty
                        ? 'فاکتور فروش'
                        : titleCtrl.text.trim(),
                    amountIrr: amt,
                    paymentLink: 'https://vimand.dataist.ir/pay/inv-$code',
                  ),
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('تولید لینک پرداخت و ثبت فاکتور'),
            ),
          ],
        ),
      ),
    );
  }

  void _openCreateInstrumentSheet() {
    String selectedType = 'cheque';
    final serialCtrl = TextEditingController(text: 'CHQ-77412');
    final beneficiaryCtrl = TextEditingController(text: 'تامین‌کننده تجهیزات');
    final amountCtrl = TextEditingController(text: '15000000');
    final dueCtrl = TextEditingController(text: '۱۴۰۵/۰۲/۱۰');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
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
                'ثبت چک یا سفته دیجیتال',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'cheque', label: Text('چک دیجیتال')),
                  ButtonSegment(
                    value: 'promissory_note',
                    label: Text('سفته دیجیتال'),
                  ),
                ],
                selected: {selectedType},
                onSelectionChanged: (s) =>
                    setLocal(() => selectedType = s.first),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: serialCtrl,
                decoration: const InputDecoration(
                  labelText: 'شماره سریال سند',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: beneficiaryCtrl,
                decoration: const InputDecoration(
                  labelText: 'در وجه / ذی‌نفع',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'مبلغ سند (ریال)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dueCtrl,
                decoration: const InputDecoration(
                  labelText: 'تاریخ سررسید',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  final amt =
                      double.tryParse(
                        amountCtrl.text.replaceAll(',', '').trim(),
                      ) ??
                      0;
                  if (amt <= 0) return;
                  widget.onIssueInstrument(
                    VimandCreditInstrument(
                      id: 'inst_${DateTime.now().microsecondsSinceEpoch}',
                      type: selectedType,
                      serialNumber: serialCtrl.text.trim(),
                      beneficiary: beneficiaryCtrl.text.trim(),
                      amountIrr: amt,
                      dueDateLabel: dueCtrl.text.trim(),
                    ),
                  );
                  Navigator.of(ctx).pop();
                },
                child: const Text('ثبت سند اعتباری'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Text(
              'فاکتورها و لینک پرداخت فروشنده',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            FilledButton.tonalIcon(
              onPressed: _openCreateInvoiceSheet,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('فاکتور جدید'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...widget.invoices.map((inv) {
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
                        inv.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        inv.isPaid ? 'تسویه شده' : 'در انتظار پرداخت',
                        style: TextStyle(
                          fontSize: 12,
                          color: inv.isPaid
                              ? VimandTheme.accentEmerald
                              : VimandTheme.accentAmber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'فروشنده: ${inv.merchantName} · مبلغ: ${widget.hideBalances ? '••••••' : '${inv.amountIrr.round()} ریال'}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          inv.paymentLink,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: inv.paymentLink),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('لینک پرداخت کپی شد.'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy, size: 18),
                      ),
                      if (!inv.isPaid)
                        FilledButton(
                          onPressed: () => widget.onSettleInvoice(inv),
                          child: const Text('پرداخت فاکتور'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        Row(
          children: [
            const Text(
              'اسناد اعتباری (چک و سفته دیجیتال)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            FilledButton.tonalIcon(
              onPressed: _openCreateInstrumentSheet,
              icon: const Icon(Icons.note_add_outlined, size: 18),
              label: const Text('ثبت سند'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...widget.instruments.map((inst) {
          final isSettled = inst.status == 'settled';
          final kindLabel = inst.type == 'cheque'
              ? 'چک دیجیتال'
              : 'سفته دیجیتال';
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(
                '$kindLabel · ${inst.serialNumber}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                'در وجه: ${inst.beneficiary} · سررسید: ${inst.dueDateLabel} · ${widget.hideBalances ? '••••••' : '${inst.amountIrr.round()} ریال'}',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: isSettled
                  ? const Text(
                      'پاس‌شده',
                      style: TextStyle(color: VimandTheme.accentEmerald),
                    )
                  : TextButton(
                      onPressed: () => widget.onSettleInstrument(inst.id),
                      child: const Text('ثبت پاس شدن'),
                    ),
            ),
          );
        }),
      ],
    );
  }
}
