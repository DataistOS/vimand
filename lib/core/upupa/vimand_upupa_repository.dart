// lib/core/upupa/vimand_upupa_repository.dart
import 'dart:async';
import 'dart:math';
import 'package:upupa_dart/upupa_dart.dart';
import '../../features/auth_kyc_settings/presentation/auth_kyc_settings_view.dart';
import '../ledger/vimand_models.dart';
import 'vimand_upupa_config.dart';

class VimandDashboardSnapshot {
  final VimandProfile profile;
  final List<VimandAccount> accounts;
  final List<VimandLedgerEntry> recentLedger;
  final bool connectedToBackend;

  const VimandDashboardSnapshot({
    required this.profile,
    required this.accounts,
    required this.recentLedger,
    required this.connectedToBackend,
  });

  String get userDisplayName => profile.fullName;

  String get kycBadge => connectedToBackend
      ? '${profile.kycLabel} · متصل به هدهد'
      : '${profile.kycLabel} · حالت محلی';

  VimandDashboardSnapshot copyWith({
    VimandProfile? profile,
    List<VimandAccount>? accounts,
    List<VimandLedgerEntry>? recentLedger,
    bool? connectedToBackend,
  }) {
    return VimandDashboardSnapshot(
      profile: profile ?? this.profile,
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
      VimandProfile loadedProfile = const VimandProfile(
        fullName: 'کاربر ویمند',
        phone: '09120000000',
        nationalId: '',
        kycLevel: 1,
      );

      try {
        final profileRecords = await client.records.getList(
          VimandUpupaConfig.profilesCollection,
        );
        if (profileRecords.isNotEmpty) {
          loadedProfile = VimandProfile.fromMap(
            _recordToMap(profileRecords.first),
          );
        }
      } catch (_) {}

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
        return _seedSnapshot(connected: true, profile: loadedProfile);
      }

      return VimandDashboardSnapshot(
        profile: loadedProfile,
        accounts: parsedAccounts.isNotEmpty
            ? parsedAccounts
            : _seedSnapshot(connected: true, profile: loadedProfile).accounts,
        recentLedger: parsedLedger,
        connectedToBackend: true,
      );
    } catch (_) {
      return _seedSnapshot(
        connected: false,
        profile: const VimandProfile(
          fullName: 'کاربر ویمند',
          phone: '09120000000',
          nationalId: '',
          kycLevel: 1,
        ),
      );
    }
  }

  Future<VimandDashboardSnapshot> saveProfile({
    required VimandDashboardSnapshot current,
    required VimandProfile updatedProfile,
  }) async {
    if (current.connectedToBackend) {
      try {
        await client.records.create(VimandUpupaConfig.profilesCollection, {
          if (config.userId != null) 'user_id': config.userId,
          ...updatedProfile.toMap(),
        });
      } catch (_) {}
    }
    return current.copyWith(profile: updatedProfile);
  }

  Future<void> recordInstrumentEvent({
    required bool connected,
    required String kind,
    required Map<String, dynamic> payload,
  }) async {
    if (!connected) return;
    try {
      await client.records.create(VimandUpupaConfig.instrumentsCollection, {
        if (config.userId != null) 'user_id': config.userId,
        'kind': kind,
        'payload': payload,
      });
    } catch (_) {}
  }

  Future<VimandDashboardSnapshot> applyWalletOperation({
    required VimandDashboardSnapshot current,
    required String direction,
    required String module,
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

    final updatedWallet = wallet.copyWith(balance: nextBalance);
    final trackingCode = _nextTrackingCode();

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

    await _persistLedgerAndAccount(
      connected: current.connectedToBackend,
      account: updatedWallet,
      entry: newEntry,
    );

    final nextAccounts = List<VimandAccount>.from(current.accounts);
    nextAccounts[walletIndex] = updatedWallet;

    return current.copyWith(
      accounts: nextAccounts,
      recentLedger: [newEntry, ...current.recentLedger],
    );
  }

  Future<VimandDashboardSnapshot> tradeAsset({
    required VimandDashboardSnapshot current,
    required VimandAccountType assetType,
    required bool isBuy,
    required double irrAmount,
    required double unitPriceIrr,
  }) async {
    if (irrAmount <= 0 || unitPriceIrr <= 0) return current;

    final walletIdx = current.accounts.indexWhere(
      (a) => a.accountType == VimandAccountType.wallet,
    );
    final assetIdx = current.accounts.indexWhere(
      (a) => a.accountType == assetType,
    );
    if (walletIdx == -1 || assetIdx == -1) return current;

    final wallet = current.accounts[walletIdx];
    final asset = current.accounts[assetIdx];
    final assetUnits = irrAmount / unitPriceIrr;

    if (isBuy && irrAmount > wallet.availableBalance) return current;
    if (!isBuy && assetUnits > asset.availableBalance) return current;

    final nextWalletBalance = isBuy
        ? wallet.balance - irrAmount
        : wallet.balance + irrAmount;
    final nextAssetBalance = isBuy
        ? asset.balance + assetUnits
        : asset.balance - assetUnits;

    final updatedWallet = wallet.copyWith(balance: nextWalletBalance);
    final updatedAsset = asset.copyWith(balance: nextAssetBalance);

    final isGold = assetType == VimandAccountType.gold;
    final moduleName = isGold ? 'gold' : 'crypto';
    final unitLabel = isGold ? 'گرم طلای ۱۸ عیار' : 'تتر (USDT)';
    final formattedUnits = assetUnits.toStringAsFixed(isGold ? 3 : 2);
    final title = isBuy
        ? 'خرید $formattedUnits $unitLabel'
        : 'فروش $formattedUnits $unitLabel';

    final entry = VimandLedgerEntry(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      trackingCode: _nextTrackingCode(),
      direction: isBuy ? 'debit' : 'credit',
      module: moduleName,
      title: title,
      amount: irrAmount,
      currency: 'IRR',
      balanceAfter: nextWalletBalance,
      status: 'completed',
      counterparty: isGold ? 'بازار طلای ویمند' : 'صرافی تتر ویمند',
      metadata: {
        'asset_units': assetUnits,
        'unit_price_irr': unitPriceIrr,
        'asset_currency': asset.currency,
      },
      createdAt: DateTime.now(),
    );

    await _persistLedgerAndAccount(
      connected: current.connectedToBackend,
      account: updatedWallet,
      entry: entry,
    );
    await _persistAccountBalance(
      connected: current.connectedToBackend,
      account: updatedAsset,
    );

    final nextAccounts = List<VimandAccount>.from(current.accounts);
    nextAccounts[walletIdx] = updatedWallet;
    nextAccounts[assetIdx] = updatedAsset;

    return current.copyWith(
      accounts: nextAccounts,
      recentLedger: [entry, ...current.recentLedger],
    );
  }

  Future<VimandDashboardSnapshot> depositOrCreateSavingPot({
    required VimandDashboardSnapshot current,
    String? existingPotId,
    required String title,
    required double targetAmount,
    required double depositIrr,
  }) async {
    final walletIdx = current.accounts.indexWhere(
      (a) => a.accountType == VimandAccountType.wallet,
    );
    if (walletIdx == -1) return current;

    final wallet = current.accounts[walletIdx];
    if (depositIrr < 0 || depositIrr > wallet.availableBalance) return current;

    final nextAccounts = List<VimandAccount>.from(current.accounts);
    VimandAccount targetPot;

    if (existingPotId != null) {
      final potIdx = nextAccounts.indexWhere((a) => a.id == existingPotId);
      if (potIdx == -1) return current;
      final existing = nextAccounts[potIdx];
      targetPot = existing.copyWith(
        balance: existing.balance + depositIrr,
        targetAmount: targetAmount > 0 ? targetAmount : existing.targetAmount,
      );
      nextAccounts[potIdx] = targetPot;
    } else {
      targetPot = VimandAccount(
        id: 'pot_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        accountType: VimandAccountType.savingPot,
        currency: 'IRR',
        balance: depositIrr,
        targetAmount: targetAmount > 0 ? targetAmount : 20000000,
      );
      nextAccounts.add(targetPot);
    }

    if (depositIrr == 0) {
      return current.copyWith(accounts: nextAccounts);
    }

    final nextWalletBalance = wallet.balance - depositIrr;
    final updatedWallet = wallet.copyWith(balance: nextWalletBalance);
    nextAccounts[walletIdx] = updatedWallet;

    final entry = VimandLedgerEntry(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      trackingCode: _nextTrackingCode(),
      direction: 'debit',
      module: 'saving_pot',
      title: 'واریز به صندوق «${targetPot.title}»',
      amount: depositIrr,
      currency: 'IRR',
      balanceAfter: nextWalletBalance,
      status: 'completed',
      counterparty: targetPot.title,
      createdAt: DateTime.now(),
    );

    await _persistLedgerAndAccount(
      connected: current.connectedToBackend,
      account: updatedWallet,
      entry: entry,
    );

    return current.copyWith(
      accounts: nextAccounts,
      recentLedger: [entry, ...current.recentLedger],
    );
  }

  Future<VimandDashboardSnapshot> payEverydayService({
    required VimandDashboardSnapshot current,
    required String module,
    required String title,
    required double amount,
    String? counterparty,
    Map<String, dynamic>? metadata,
  }) async {
    if (amount <= 0) return current;

    final walletIdx = current.accounts.indexWhere(
      (a) => a.accountType == VimandAccountType.wallet,
    );
    if (walletIdx == -1) return current;

    final wallet = current.accounts[walletIdx];
    if (amount > wallet.availableBalance) return current;

    final nextWalletBalance = wallet.balance - amount;
    final updatedWallet = wallet.copyWith(balance: nextWalletBalance);

    final entry = VimandLedgerEntry(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      trackingCode: _nextTrackingCode(),
      direction: 'debit',
      module: module,
      title: title,
      amount: amount,
      currency: 'IRR',
      balanceAfter: nextWalletBalance,
      status: 'completed',
      counterparty: counterparty,
      metadata: metadata,
      createdAt: DateTime.now(),
    );

    await _persistLedgerAndAccount(
      connected: current.connectedToBackend,
      account: updatedWallet,
      entry: entry,
    );

    final nextAccounts = List<VimandAccount>.from(current.accounts);
    nextAccounts[walletIdx] = updatedWallet;

    return current.copyWith(
      accounts: nextAccounts,
      recentLedger: [entry, ...current.recentLedger],
    );
  }

  Future<void> _persistLedgerAndAccount({
    required bool connected,
    required VimandAccount account,
    required VimandLedgerEntry entry,
  }) async {
    if (!connected) return;
    try {
      await client.records.create(VimandUpupaConfig.ledgerCollection, {
        if (config.userId != null) 'user_id': config.userId,
        'account_id': account.id,
        'tracking_code': entry.trackingCode,
        'direction': entry.direction,
        'module': entry.module,
        'title': entry.title,
        'amount': entry.amount,
        'fee': 0,
        'currency': entry.currency,
        'balance_after': entry.balanceAfter,
        'status': entry.status,
        if (entry.counterparty != null && entry.counterparty!.isNotEmpty)
          'counterparty': entry.counterparty,
        if (entry.metadata != null) 'metadata': entry.metadata,
      });
      await _persistAccountBalance(connected: connected, account: account);
    } catch (_) {}
  }

  Future<void> _persistAccountBalance({
    required bool connected,
    required VimandAccount account,
  }) async {
    if (!connected || account.id.startsWith('acc_')) return;
    try {
      await client.records.update(
        VimandUpupaConfig.accountsCollection,
        account.id,
        {'balance': account.balance},
      );
    } catch (_) {}
  }

  String _nextTrackingCode() => 'VMD-${100000 + Random().nextInt(899999)}';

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

  VimandDashboardSnapshot _seedSnapshot({
    required bool connected,
    required VimandProfile profile,
  }) {
    final now = DateTime.now();
    return VimandDashboardSnapshot(
      profile: profile,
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
          title: 'صندوق سفر شمال',
          accountType: VimandAccountType.savingPot,
          currency: 'IRR',
          balance: 12000000,
          targetAmount: 20000000,
        ),
        VimandAccount(
          id: 'acc_gold',
          title: 'طلای آب‌شده ۱۸ عیار',
          accountType: VimandAccountType.gold,
          currency: 'GOLD_GR',
          balance: 1.45,
        ),
        VimandAccount(
          id: 'acc_crypto_usdt',
          title: 'کیف پول تتر (USDT)',
          accountType: VimandAccountType.crypto,
          currency: 'USDT',
          balance: 185.0,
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
