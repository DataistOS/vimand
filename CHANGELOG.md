# Changelog

## [0.1.0] - 2026-12-15

### Added
- Modular Flutter project structure separating `core/` (`theme`, `upupa`, `ledger`) and `features/wallet_dashboard/`.
- Light and dark financial themes (`VimandTheme`) with RTL Persian localization support.
- Upupa backend repository (`VimandUpupaRepository`) integrating `upupa_dart` record operations (`vimand_accounts`, `vimand_ledger`) and real-time `SSE` subscriptions, with local fallback support.
- Phase 1 wallet dashboard (`VimandDashboardPage`) supporting wallet top-up, withdrawal, and peer-to-peer (`P2P`) transfers.
- Immutable ledger transaction history with search, direction and module filters, balance visibility toggle, and transaction receipt sheets with tracking code copy.
- Initial widget smoke test suite and repository configuration (`VERSION`, `.gitignore`, `LICENSE`).