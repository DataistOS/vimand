// lib/features/wallet_dashboard/data/vimand_phase_one_service.dart
import 'package:upupa_dart/upupa_dart.dart';
import '../../../core/ledger/vimand_models.dart';
import '../../../core/upupa/vimand_upupa_config.dart';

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
}

class VimandPhaseOneService {
  final VimandUpupaConfig config;
  late final UpupaClient upupaClient;

  VimandPhaseOneService({required this.config})
    : upupaClient = UpupaClient(config.baseUrl);

  Future<VimandDashboardSnapshot> loadDashboard() async {
    try {
      // TODO: Connect collection list/subscribe calls once UpupaClient collection methods are invoked.
      return _fallbackSnapshot(connected: false);
    } catch (_) {
      return _fallbackSnapshot(connected: false);
    }
  }

  VimandDashboardSnapshot _fallbackSnapshot({required bool connected}) {
    final now = DateTime.now();
    return VimandDashboardSnapshot(
      userDisplayName: 'کاربر ویمند',
      kycBadge: 'تایید هویت پایه',
      connectedToBackend: connected,
      accounts: const [
        VimandAccount(
          id: 'acc_wallet_main',
          title: 'کیف پول اصلی',
          accountType: VimandAccountType.wallet,
          currency: 'IRR',
          balance: 48500000,
          blockedBalance: 0,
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
        VimandLedgerEntry(
          id: 'tx_3',
          trackingCode: 'VMD-904720',
          direction: 'debit',
          module: 'bill',
          title: 'پرداخت قبض برق',
          amount: 840000,
          currency: 'IRR',
          balanceAfter: 36700000,
          status: 'completed',
          counterparty: 'شرکت توزیع برق',
          createdAt: now.subtract(const Duration(days: 1)),
        ),
      ],
    );
  }
}
