# Changelog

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