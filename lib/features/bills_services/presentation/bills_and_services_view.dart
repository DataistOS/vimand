// lib/features/bills_services/presentation/bills_and_services_view.dart
import 'package:flutter/material.dart';
import '../../../core/ledger/vimand_models.dart';
import '../../../core/theme/vimand_theme.dart';

class _ServiceItem {
  final String module;
  final String title;
  final String subtitle;
  final String counterparty;
  final int defaultAmount;
  final IconData icon;
  final Color color;
  final String? inputHint;
  final bool isEveryday;

  const _ServiceItem({
    required this.module,
    required this.title,
    required this.subtitle,
    required this.counterparty,
    required this.defaultAmount,
    required this.icon,
    required this.color,
    this.inputHint,
    required this.isEveryday,
  });
}

class BillsAndServicesView extends StatelessWidget {
  final VimandAccount walletAccount;
  final bool hideBalances;
  final Future<void> Function({
    required String module,
    required String title,
    required double amount,
    String? counterparty,
    Map<String, dynamic>? metadata,
  })
  onPayService;

  const BillsAndServicesView({
    super.key,
    required this.walletAccount,
    required this.hideBalances,
    required this.onPayService,
  });

  static const List<_ServiceItem> _items = [
    // Everyday core modules
    _ServiceItem(
      module: 'card_transfer',
      title: 'کارت‌به‌کارت و درگاه',
      subtitle: 'انتقال سریع به کارت مقصد یا تسویه درگاه',
      counterparty: 'سوئیچ کارت ویمند',
      defaultAmount: 2500000,
      icon: Icons.credit_card,
      color: VimandTheme.accentCyan,
      inputHint: 'شماره کارت مقصد (۱۶ رقمی)',
      isEveryday: true,
    ),
    _ServiceItem(
      module: 'mobile',
      title: 'خدمات موبایل',
      subtitle: 'خرید شارژ، بسته اینترنت و پرداخت میان‌دوره',
      counterparty: 'اپراتور موبایل',
      defaultAmount: 500000,
      icon: Icons.sim_card,
      color: VimandTheme.accentEmerald,
      inputHint: 'شماره موبایل (مثلاً 0912...)',
      isEveryday: true,
    ),
    _ServiceItem(
      module: 'bill',
      title: 'قبوض خدماتی',
      subtitle: 'برق، آب، گاز و تلفن با شناسه یا اسکن بارکد',
      counterparty: 'شرکت خدمات عمومی',
      defaultAmount: 950000,
      icon: Icons.receipt_long,
      color: VimandTheme.accentAmber,
      inputHint: 'شناسه قبض / بارکد قبض',
      isEveryday: true,
    ),
    _ServiceItem(
      module: 'auto_pay',
      title: 'پرداخت خودکار و اشتراک',
      subtitle: 'تنظیم سررسید دوره‌ای و تمدید خودکار اشتراک‌ها',
      counterparty: 'سرویس پرداخت دوره‌ای',
      defaultAmount: 1200000,
      icon: Icons.autorenew,
      color: Color(0xFFA855F7),
      inputHint: 'عنوان اشتراک یا سرویس دوره‌ای',
      isEveryday: true,
    ),
    _ServiceItem(
      module: 'split_bill',
      title: 'تقسیم هزینه گروهی (Split Bill)',
      subtitle: 'محاسبه سهم هر نفر و تسویه دنگ گروهی',
      counterparty: 'گروه دنگ ویمند',
      defaultAmount: 750000,
      icon: Icons.groups,
      color: Color(0xFF3B82F6),
      inputHint: 'عنوان خرج گروهی یا تعداد نفرات',
      isEveryday: true,
    ),

    // Supplementary modules
    _ServiceItem(
      module: 'car',
      title: 'خدمات خودرو',
      subtitle: 'استعلام و پرداخت خلافی، عوارض آزادراه و طرح',
      counterparty: 'سامانه خدمات خودرو',
      defaultAmount: 1400000,
      icon: Icons.directions_car,
      color: VimandTheme.accentRose,
      inputHint: 'شماره پلاک یا شماره VIN',
      isEveryday: false,
    ),
    _ServiceItem(
      module: 'insurance',
      title: 'بیمه',
      subtitle: 'صدور و تمدید بیمه‌نامه شخص ثالث، بدنه و درمان',
      counterparty: 'کارگزاری بیمه ویمند',
      defaultAmount: 3800000,
      icon: Icons.shield_outlined,
      color: Color(0xFF14B8A6),
      inputHint: 'شماره بیمه‌نامه یا پلاک',
      isEveryday: false,
    ),
    _ServiceItem(
      module: 'ticket',
      title: 'بلیت و سفر',
      subtitle: 'رزرو بلیت قطار، اتوبوس، پرواز و رویداد',
      counterparty: 'سامانه سفر ویمند',
      defaultAmount: 4200000,
      icon: Icons.confirmation_number_outlined,
      color: Color(0xFF6366F1),
      inputHint: 'مبدأ - مقصد یا کد رویداد',
      isEveryday: false,
    ),
    _ServiceItem(
      module: 'voucher',
      title: 'ووچر و تخفیف',
      subtitle: 'خرید گیفت‌کارت و فعال‌سازی کد تخفیف',
      counterparty: 'فروشگاه ووچر ویمند',
      defaultAmount: 1000000,
      icon: Icons.card_giftcard,
      color: Color(0xFFEC4899),
      inputHint: 'نوع گیفت‌کارت یا کد تخفیف',
      isEveryday: false,
    ),
  ];

  void _openServiceSheet(BuildContext context, _ServiceItem item) {
    final amountCtrl = TextEditingController(
      text: item.defaultAmount.toString(),
    );
    final refCtrl = TextEditingController();
    final splitCountCtrl = TextEditingController(text: '3');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocalState) {
          final totalAmt =
              double.tryParse(amountCtrl.text.replaceAll(',', '').trim()) ?? 0;
          final members = (int.tryParse(splitCountCtrl.text.trim()) ?? 1).clamp(
            1,
            50,
          );
          final perMember = totalAmt / members;

          return Padding(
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
                Row(
                  children: [
                    Icon(item.icon, color: item.color),
                    const SizedBox(width: 8),
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: refCtrl,
                  decoration: InputDecoration(
                    labelText: item.inputHint ?? 'شناسه یا توضیح',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setLocalState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'مبلغ (ریال)',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (item.module == 'split_bill') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: splitCountCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setLocalState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'تعداد نفرات گروه',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'سهم هر نفر: ${perMember.round()} ریال',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  'موجودی قابل پرداخت کیف پول: ${hideBalances ? '••••••' : '${walletAccount.availableBalance.round()} ریال'}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () async {
                    if (totalAmt <= 0 ||
                        totalAmt > walletAccount.availableBalance) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'مبلغ نامعتبر یا بیشتر از موجودی کیف پول است.',
                          ),
                        ),
                      );
                      return;
                    }
                    final refText = refCtrl.text.trim();
                    await onPayService(
                      module: item.module,
                      title: refText.isNotEmpty
                          ? '${item.title} · $refText'
                          : item.title,
                      amount: totalAmt,
                      counterparty: refText.isNotEmpty
                          ? refText
                          : item.counterparty,
                      metadata: item.module == 'split_bill'
                          ? {
                              'members': members,
                              'per_member_irr': perMember.round(),
                            }
                          : null,
                    );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'پرداخت «${item.title}» در دفتر کل ثبت شد.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('پرداخت و ثبت در دفتر کل'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final everyday = _items.where((e) => e.isEveryday).toList();
    final supplementary = _items.where((e) => !e.isEveryday).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'ماژول‌های پرتکرار روزمره',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ...everyday.map((item) => _buildTile(context, item)),
        const SizedBox(height: 16),
        const Text(
          'خدمات تکمیلی و سفر',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ...supplementary.map((item) => _buildTile(context, item)),
      ],
    );
  }

  Widget _buildTile(BuildContext context, _ServiceItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => _openServiceSheet(context, item),
        leading: CircleAvatar(
          backgroundColor: item.color.withValues(alpha: 0.14),
          child: Icon(item.icon, color: item.color, size: 20),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(item.subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_left),
      ),
    );
  }
}
