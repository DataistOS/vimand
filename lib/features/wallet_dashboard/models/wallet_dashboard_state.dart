// features/wallet_dashboard/models/wallet_dashboard_state.dart
import '../../../core/ledger/vimand_models.dart';

class WalletDashboardState {
  final List<VimandAccount> accounts;
  final List<VimandLedgerEntry> ledger;
  final bool hideBalances;

  const WalletDashboardState({
    required this.accounts,
    required this.ledger,
    this.hideBalances = false,
  });

  double totalIrrEquivalent({
    required double goldGramPriceIrr,
    required double usdtPriceIrr,
  }) {
    return accounts.fold<double>(0, (sum, acc) {
      switch (acc.accountType) {
        case VimandAccountType.gold:
          return sum + (acc.balance * goldGramPriceIrr);
        case VimandAccountType.crypto:
          return sum + (acc.balance * usdtPriceIrr);
        case VimandAccountType.wallet:
        case VimandAccountType.savingPot:
        case VimandAccountType.creditLine:
          return sum + acc.balance;
      }
    });
  }
}
