// lib/core/upupa/vimand_upupa_config.dart
class VimandUpupaConfig {
  final String baseUrl;
  final String? authToken;
  final String? userId;

  const VimandUpupaConfig({
    this.baseUrl = 'http://127.0.0.1:8090',
    this.authToken,
    this.userId,
  });

  static const String profilesCollection = 'vimand_profiles';
  static const String accountsCollection = 'vimand_accounts';
  static const String ledgerCollection = 'vimand_ledger';
  static const String instrumentsCollection = 'vimand_instruments';
}
