# Changelog

## [0.1.4] - 2026-12-16

### Added
- Profile management, OTP verification, basic KYC level tracking (`vimand_profiles`), and theme/privacy/notification settings view (`AuthKycAndSettingsView`).
- Consolidated dashboard state helper (`WalletDashboardState`) for total IRR net worth valuation across accounts.
- Full dashboard tab integration across Phase 1 (Wallet & Ledger), Phase 2 (Gold/Crypto & Wealth/Pots), Phase 3 (Bills & Services), Phase 4 (Credit/BNPL, Business/Instruments, and Smart Insights/Support), and Account/Settings.
- Additional ledger module filter chips for Phase 3 and Phase 4 flows (`bill`, `mobile`, `card_transfer`, `split_bill`, `bnpl`, `invoice`).

### Changed
- Extended `VimandUpupaRepository` with `saveProfile` and `recordInstrumentEvent` to persist profile/KYC state and financial instrument events in Upupa collections with local fallback support.

## [0.1.3] - 2026-12-16

### Added
- Phase 4 domain models (`phase_four_models.dart`) covering virtual cards (`VimandVirtualCard`), BNPL installment plans (`BnplInstallmentPlan`), merchant invoices (`VimandMerchantInvoice`), digital cheques/promissory notes (`VimandCreditInstrument`), and ledger-linked support tickets (`VimandSupportTicket`).
- Virtual card management, dynamic credit line estimation, and BNPL installment schedule calculator with first-installment ledger payment (`CreditAndBnplView`).
- Merchant invoice generation with copyable payment links and settlement actions, alongside digital cheque and promissory note registration and settlement (`BusinessAndInstrumentsView`).
- Loyalty points and cashback estimation, behavioral cash-flow/spending module breakdown, and transaction-linked support ticketing (`SmartInsightsAndSupportView`).

## [0.1.2] - 2026-12-16

### Added
- Everyday payments and bill services view (`BillsAndServicesView`) covering card transfers/gateway, mobile top-up/data packages, utility bills, recurring auto-pay subscriptions, and group expense splitting (`Split Bill`) with per-member share calculation.
- Supplementary lifestyle and travel modules covering vehicle services, insurance, travel/event tickets, and vouchers/discounts.
- `payEverydayService` method in `VimandUpupaRepository` for wallet balance validation, balance updates, and immutable ledger recording with module metadata.

## [0.1.1] - 2026-12-16

### Added
- Gold (18k gram) and crypto (`USDT`) trading calculator with buy/sell execution and dual-account ledger recording (`InvestGoldCryptoView`).
- Goal-based saving pots (`saving_pot`) creation and deposits with goal progress tracking.
- Aggregated net worth calculation and asset allocation breakdown (`WealthAndPotsView`).
- Bottom navigation integration (`کیف پول و دفتر کل`, `طلا و رمزارز`, `ثروت و اهداف`) and ledger filtering by `gold`, `crypto`, and `saving_pot` modules.

### Changed
- Extended `VimandAccount` and `VimandLedgerEntry` models with goal targets (`targetAmount`), progress ratios, and ledger transaction `metadata`.
- Expanded `VimandUpupaRepository` with `tradeAsset` and `depositOrCreateSavingPot` persistence and local fallback support.

## [0.1.0] - 2026-12-15

### Added
- Modular Flutter project structure separating `core/` (`theme`, `upupa`, `ledger`) and `features/wallet_dashboard/`.
- Light and dark financial themes (`VimandTheme`) with RTL Persian localization support.
- Upupa backend repository (`VimandUpupaRepository`) integrating `upupa_dart` record operations (`vimand_accounts`, `vimand_ledger`) and real-time `SSE` subscriptions, with local fallback support.
- Phase 1 wallet dashboard (`VimandDashboardPage`) supporting wallet top-up, withdrawal, and peer-to-peer (`P2P`) transfers.
- Immutable ledger transaction history with search, direction and module filters, balance visibility toggle, and transaction receipt sheets with tracking code copy.
- Initial widget smoke test suite and repository configuration (`VERSION`, `.gitignore`, `LICENSE`).

## [0.1.0] - 2026-12-15

### Added
- Modular Flutter project structure separating `core/` (`theme`, `upupa`, `ledger`) and `features/wallet_dashboard/`.
- Light and dark financial themes (`VimandTheme`) with RTL Persian localization support.
- Upupa backend repository (`VimandUpupaRepository`) integrating `upupa_dart` record operations (`vimand_accounts`, `vimand_ledger`) and real-time `SSE` subscriptions, with local fallback support.
- Phase 1 wallet dashboard (`VimandDashboardPage`) supporting wallet top-up, withdrawal, and peer-to-peer (`P2P`) transfers.
- Immutable ledger transaction history with search, direction and module filters, balance visibility toggle, and transaction receipt sheets with tracking code copy.
- Initial widget smoke test suite and repository configuration (`VERSION`, `.gitignore`, `LICENSE`).