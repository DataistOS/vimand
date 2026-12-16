import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/ledger/vimand_models.dart';
import '../../../core/upupa/vimand_upupa_config.dart';
import '../../../core/upupa/vimand_upupa_repository.dart';
import '../../home_wealth/presentation/wealth_and_pots_view.dart';
import '../../invest_gold_crypto/presentation/invest_gold_crypto_view.dart';
import 'widgets/wallet_action_sheets.dart';
import 'widgets/wallet_balance_card.dart';

class VimandDashboardPage extends StatefulWidget {
  final VimandUpupaConfig config;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const VimandDashboardPage({
    super.key,
    this.config = const VimandUpupaConfig(),
    this.isDarkMode = true,
    required this.onToggleTheme,
  });

  @override
  State<VimandDashboardPage> createState() => _VimandDashboardPageState();
}

class _VimandDashboardPageState extends State<VimandDashboardPage> {
  late final VimandUpupaRepository _repo;
  StreamSubscription? _realtimeSub;
  VimandDashboardSnapshot? _snapshot;
  int _tabIndex = 0;
  bool _loading = true;
  bool _hideBalances = false;
  String _directionFilter = 'all';
  String _moduleFilter = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _repo = VimandUpupaRepository(config: widget.config);
    _load();
    _startRealtime();
  }

  void _startRealtime() {
    try {
      _realtimeSub = _repo.watchRealtime().listen(
        (_) => _load(silent: true),
        onError: (_) {},
      );
    } catch (_) {}
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    final data = await _repo.fetchSnapshot();
    if (!mounted) return;
    setState(() {
      _snapshot = data;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _realtimeSub?.cancel();
    _repo.dispose();
    super.dispose();
  }

  VimandAccount _accountByType(VimandAccountType type, VimandAccount fallback) {
    return (_snapshot?.accounts ?? const [])
            .where((a) => a.accountType == type)
            .cast<VimandAccount?>()
            .firstWhere((a) => a != null, orElse: () => null) ??
        fallback;
  }

  VimandAccount get _primaryWallet => _accountByType(
    VimandAccountType.wallet,
    const VimandAccount(
      id: 'acc_wallet_main',
      title: 'کیف پول اصلی',
      accountType: VimandAccountType.wallet,
      currency: 'IRR',
      balance: 0,
    ),
  );

  VimandAccount get _goldAccount => _accountByType(
    VimandAccountType.gold,
    const VimandAccount(
      id: 'acc_gold',
      title: 'طلای آب‌شده ۱۸ عیار',
      accountType: VimandAccountType.gold,
      currency: 'GOLD_GR',
      balance: 0,
    ),
  );

  VimandAccount get _cryptoAccount => _accountByType(
    VimandAccountType.crypto,
    const VimandAccount(
      id: 'acc_crypto_usdt',
      title: 'کیف پول تتر (USDT)',
      accountType: VimandAccountType.crypto,
      currency: 'USDT',
      balance: 0,
    ),
  );

  void _openOperation(WalletActionMode initialMode) {
    final snap = _snapshot;
    if (snap == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => WalletOperationSheet(
        initialMode: initialMode,
        availableBalance: _primaryWallet.availableBalance,
        onSubmit: (mode, amount, counterparty, note) async {
          final defaultTitle = switch (mode) {
            WalletActionMode.topUp => 'شارژ کیف پول',
            WalletActionMode.withdraw => 'برداشت از کیف پول',
            WalletActionMode.p2pTransfer => 'انتقال همتا به همتا (P2P)',
          };

          final updated = await _repo.applyWalletOperation(
            current: snap,
            direction: mode.direction,
            module: mode.module,
            title: note.isNotEmpty ? note : defaultTitle,
            amount: amount,
            counterparty: counterparty,
          );
          if (!mounted) return;
          setState(() => _snapshot = updated);
        },
      ),
    );
  }

  void _openReceipt(VimandLedgerEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => TransactionReceiptSheet(entry: entry),
    );
  }

  List<VimandLedgerEntry> get _filteredLedger {
    final items = _snapshot?.recentLedger ?? const <VimandLedgerEntry>[];
    return items.where((item) {
      final matchesDir =
          _directionFilter == 'all' || item.direction == _directionFilter;
      final matchesMod = _moduleFilter == 'all' || item.module == _moduleFilter;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.trackingCode.toLowerCase().contains(q) ||
          (item.counterparty?.toLowerCase().contains(q) ?? false);
      return matchesDir && matchesMod && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ویمند (VimanD)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              snapshot == null
                  ? 'در حال بارگذاری...'
                  : '${snapshot.userDisplayName} · ${snapshot.kycBadge}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            tooltip: 'تغییر تم روشن/تیره',
          ),
          IconButton(
            onPressed: () => _load(),
            icon: const Icon(Icons.refresh),
            tooltip: 'بروزرسانی',
          ),
        ],
      ),
      body: _loading && snapshot == null
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _tabIndex,
              children: [
                _buildWalletAndLedgerTab(),
                InvestGoldCryptoView(
                  walletAccount: _primaryWallet,
                  goldAccount: _goldAccount,
                  cryptoAccount: _cryptoAccount,
                  hideBalances: _hideBalances,
                  onTrade:
                      ({
                        required assetType,
                        required isBuy,
                        required irrAmount,
                        required unitPriceIrr,
                      }) async {
                        final current = _snapshot;
                        if (current == null) return;
                        final updated = await _repo.tradeAsset(
                          current: current,
                          assetType: assetType,
                          isBuy: isBuy,
                          irrAmount: irrAmount,
                          unitPriceIrr: unitPriceIrr,
                        );
                        if (!mounted) return;
                        setState(() => _snapshot = updated);
                      },
                ),
                WealthAndPotsView(
                  accounts: snapshot?.accounts ?? const [],
                  hideBalances: _hideBalances,
                  onSavePot:
                      ({
                        existingPotId,
                        required title,
                        required targetAmount,
                        required depositIrr,
                      }) async {
                        final current = _snapshot;
                        if (current == null) return;
                        final updated = await _repo.depositOrCreateSavingPot(
                          current: current,
                          existingPotId: existingPotId,
                          title: title,
                          targetAmount: targetAmount,
                          depositIrr: depositIrr,
                        );
                        if (!mounted) return;
                        setState(() => _snapshot = updated);
                      },
                ),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'کیف پول و دفتر کل',
          ),
          NavigationDestination(
            icon: Icon(Icons.currency_exchange_outlined),
            selectedIcon: Icon(Icons.currency_exchange),
            label: 'طلا و رمزارز',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'ثروت و اهداف',
          ),
        ],
      ),
    );
  }

  Widget _buildWalletAndLedgerTab() {
    return RefreshIndicator(
      onRefresh: () => _load(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WalletBalanceCard(
            primaryWallet: _primaryWallet,
            hideBalances: _hideBalances,
            onToggleHide: () => setState(() => _hideBalances = !_hideBalances),
            onTopUp: () => _openOperation(WalletActionMode.topUp),
            onTransfer: () => _openOperation(WalletActionMode.p2pTransfer),
            onCardTransfer: () => _openOperation(WalletActionMode.withdraw),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Text(
                'دفتر کل تراکنش‌ها',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                '${_filteredLedger.length} مورد',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: const InputDecoration(
              hintText: 'جستجو بر اساس عنوان، کد پیگیری یا طرف حساب...',
              prefixIcon: Icon(Icons.search, size: 20),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _dirChip('همه', 'all'),
              _dirChip('واریز', 'credit'),
              _dirChip('برداشت', 'debit'),
              _modChip('همه ماژول‌ها', 'all'),
              _modChip('کیف پول', 'wallet'),
              _modChip('P2P', 'p2p'),
              _modChip('طلا', 'gold'),
              _modChip('رمزارز', 'crypto'),
              _modChip('صندوق', 'saving_pot'),
            ],
          ),
          const SizedBox(height: 12),
          if (_filteredLedger.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('تراکنشی با این فیلتر یافت نشد.')),
              ),
            )
          else
            ..._filteredLedger.map(_buildLedgerTile),
        ],
      ),
    );
  }

  Widget _dirChip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: _directionFilter == value,
      onSelected: (_) => setState(() => _directionFilter = value),
    );
  }

  Widget _modChip(String label, String value) {
    return FilterChip(
      label: Text(label),
      selected: _moduleFilter == value,
      onSelected: (_) => setState(() => _moduleFilter = value),
    );
  }

  Widget _buildLedgerTile(VimandLedgerEntry item) {
    final isCredit = item.isCredit;
    final sign = isCredit ? '+' : '-';
    final color = isCredit ? const Color(0xFF10B981) : const Color(0xFFF43F5E);
    final amountText = _hideBalances
        ? '••••••'
        : '$sign${item.amount.round()} ${item.currency == 'IRR' ? 'ریال' : item.currency}';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => _openReceipt(item),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(
            isCredit ? Icons.south_west : Icons.north_east,
            color: color,
            size: 20,
          ),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${item.trackingCode} · ${item.module}${item.counterparty != null ? ' · ${item.counterparty}' : ''}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Text(
          amountText,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}
