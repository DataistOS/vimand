import 'dart:async';
import 'dart:math';
import 'package:upupa_dart/upupa_dart.dart';
import '../ledger/vimand_models.dart';
import 'vimand_upupa_config.dart';

class VimandDashboardSnapshot {
  final String userDisplayName;
  final String kycBadge;
  final List<VimandAccount> accounts;
  final List<VimandLedgerEntry> recentLedger;
  final bool connectedToBackend;

  const VimandDashboardSnapshot({
    required this.userDisplayName,
    required this.kycBadge,
    required this.accounts,
    required this.recentLedger,
    required this.connectedToBackend,
  });

  VimandDashboardSnapshot copyWith({
    String? userDisplayName,
    String? kycBadge,
    List<VimandAccount>? accounts,
    List<VimandLedgerEntry>? recentLedger,
    bool? connectedToBackend,
  }) {
    return VimandDashboardSnapshot(
      userDisplayName: userDisplayName ?? this.userDisplayName,
      kycBadge: kycBadge ?? this.kycBadge,
      accounts: accounts ?? this.accounts,
      recentLedger: recentLedger ?? this.recentLedger,
      connectedToBackend: connectedToBackend ?? this.connectedToBackend,
    );
  }
}

class VimandUpupaRepository {
  final VimandUpupaConfig config;
  late final UpupaClient client;

  VimandUpupaRepository({required this.config})
    : client = UpupaClient(config.baseUrl);

  Stream<RealtimeEvent> watchRealtime({String? topic}) {
    return client.realtime.subscribe(topic: topic);
  }

  Future<VimandDashboardSnapshot> fetchSnapshot() async {
    try {
      final accountRecords = await client.records.getList(
        VimandUpupaConfig.accountsCollection,
      );
      final ledgerRecords = await client.records.getList(
        VimandUpupaConfig.ledgerCollection,
      );

      final parsedAccounts = accountRecords
          .map((r) => VimandAccount.fromMap(_recordToMap(r)))
          .toList();
      final parsedLedger = ledgerRecords
          .map((r) => VimandLedgerEntry.fromMap(_recordToMap(r)))
          .toList();

      if (parsedAccounts.isEmpty && parsedLedger.isEmpty) {
        return _seedSnapshot(connected: true);
      }

      return VimandDashboardSnapshot(
        userDisplayName: 'کاربر ویمند',
        kycBadge: 'متصل به هدهد (Upupa)',
        accounts: parsedAccounts.isNotEmpty
            ? parsedAccounts
            : _seedSnapshot(connected: true).accounts,
        recentLedger: parsedLedger,
        connectedToBackend: true,
      );
    } catch (_) {
      return _seedSnapshot(connected: false);
    }
  }

  Future<VimandDashboardSnapshot> applyWalletOperation({
    required VimandDashboardSnapshot current,
    required String direction, // credit | debit
    required String module, // wallet | p2p
    required String title,
    required double amount,
    String? counterparty,
  }) async {
    final walletIndex = current.accounts.indexWhere(
      (a) => a.accountType == VimandAccountType.wallet,
    );
    if (walletIndex == -1) return current;

    final wallet = current.accounts[walletIndex];
    final nextBalance = direction == 'credit'
        ? wallet.balance + amount
        : (wallet.balance - amount).clamp(0.0, double.infinity);

    final updatedWallet = VimandAccount(
      id: wallet.id,
      title: wallet.title,
      accountType: wallet.accountType,
      currency: wallet.currency,
      balance: nextBalance,
      blockedBalance: wallet.blockedBalance,
      status: wallet.status,
    );

    final trackingCode = 'VMD-${100000 + Random().nextInt(899999)}';
    final newEntry = VimandLedgerEntry(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      trackingCode: trackingCode,
      direction: direction,
      module: module,
      title: title,
      amount: amount,
      currency: wallet.currency,
      balanceAfter: nextBalance,
      status: 'completed',
      counterparty: counterparty,
      createdAt: DateTime.now(),
    );

    if (current.connectedToBackend) {
      try {
        await client.records.create(VimandUpupaConfig.ledgerCollection, {
          if (config.userId != null) 'user_id': config.userId,
          'account_id': wallet.id,
          'tracking_code': trackingCode,
          'direction': direction,
          'module': module,
          'title': title,
          'amount': amount,
          'fee': 0,
          'currency': wallet.currency,
          'balance_after': nextBalance,
          'status': 'completed',
          if (counterparty != null && counterparty.isNotEmpty)
            'counterparty': counterparty,
        });
        if (wallet.id != 'acc_wallet_main') {
          await client.records.update(
            VimandUpupaConfig.accountsCollection,
            wallet.id,
            {'balance': nextBalance},
          );
        }
      } catch (_) {
        // Keep local optimistic update if backend record write fails
      }
    }

    final nextAccounts = List<VimandAccount>.from(current.accounts);
    nextAccounts[walletIndex] = updatedWallet;

    return current.copyWith(
      accounts: nextAccounts,
      recentLedger: [newEntry, ...current.recentLedger],
    );
  }

  Map<String, dynamic> _recordToMap(dynamic record) {
    if (record is Map<String, dynamic>) return record;
    final map = <String, dynamic>{};
    try {
      if (record.id != null) map['id'] = record.id;
    } catch (_) {}
    try {
      if (record.data is Map<String, dynamic>) {
        map.addAll(record.data as Map<String, dynamic>);
      }
    } catch (_) {}
    return map;
  }

  void dispose() {
    client.dispose();
  }

  VimandDashboardSnapshot _seedSnapshot({required bool connected}) {
    final now = DateTime.now();
    return VimandDashboardSnapshot(
      userDisplayName: 'کاربر ویمند',
      kycBadge: connected ? 'متصل به هدهد' : 'حالت آفلاین / محلی',
      connectedToBackend: connected,
      accounts: const [
        VimandAccount(
          id: 'acc_wallet_main',
          title: 'کیف پول اصلی',
          accountType: VimandAccountType.wallet,
          currency: 'IRR',
          balance: 48500000,
        ),
        VimandAccount(
          id: 'acc_saving_trip',
          title: 'صندوق پس‌انداز',
          accountType: VimandAccountType.savingPot,
          currency: 'IRR',
          balance: 12000000,
        ),
        VimandAccount(
          id: 'acc_gold',
          title: 'دارایی طلا',
          accountType: VimandAccountType.gold,
          currency: 'GOLD_GR',
          balance: 1.45,
        ),
      ],
      recentLedger: [
        VimandLedgerEntry(
          id: 'tx_1',
          trackingCode: 'VMD-904812',
          direction: 'credit',
          module: 'wallet',
          title: 'شارژ مستقیم کیف پول',
          amount: 15000000,
          currency: 'IRR',
          balanceAfter: 48500000,
          status: 'completed',
          counterparty: 'درگاه پرداخت',
          createdAt: now.subtract(const Duration(minutes: 25)),
        ),
        VimandLedgerEntry(
          id: 'tx_2',
          trackingCode: 'VMD-904795',
          direction: 'debit',
          module: 'p2p',
          title: 'انتقال همتا به همتا (P2P)',
          amount: 3200000,
          currency: 'IRR',
          balanceAfter: 33500000,
          status: 'completed',
          counterparty: '0912***4510',
          createdAt: now.subtract(const Duration(hours: 3)),
        ),
      ],
    );
  }
}
