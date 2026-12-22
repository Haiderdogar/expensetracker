import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/wallet_currency/providers/wallet_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';

part 'profile_draft_provider.g.dart';

class ProfileDraft {
  const ProfileDraft({
    this.name = '',
    this.email = '',
    this.walletName = '',
    this.savedName = '',
    this.savedEmail = '',
    this.savedWalletName = '',
    this.walletId,
    this.isGoogleAccount = false,
    this.isEditing = false,
    this.isLoading = true,
    this.isSaving = false,
    this.loadFailed = false,
    this.isInitialized = false,
  });

  final String name;
  final String email;
  final String walletName;
  final String savedName;
  final String savedEmail;
  final String savedWalletName;
  final String? walletId;
  final bool isGoogleAccount;
  final bool isEditing;
  final bool isLoading;
  final bool isSaving;
  final bool loadFailed;
  final bool isInitialized;

  ProfileDraft get committed => copyWith(
    name: name.trim(),
    savedName: name.trim(),
    walletName: walletName.trim(),
    savedWalletName: walletName.trim(),
    isEditing: false,
    isSaving: false,
  );
  ProfileDraft get reverted =>
      copyWith(name: savedName, walletName: savedWalletName, isEditing: false);

  bool get hasChanges =>
      name.trim() != savedName ||
      email.trim() != savedEmail ||
      walletName.trim() != savedWalletName;

  ProfileDraft copyWith({
    String? name,
    String? email,
    String? walletName,
    String? savedName,
    String? savedEmail,
    String? savedWalletName,
    String? walletId,
    bool? isGoogleAccount,
    bool? isEditing,
    bool? isLoading,
    bool? isSaving,
    bool? loadFailed,
    bool? isInitialized,
  }) {
    return ProfileDraft(
      name: name ?? this.name,
      email: email ?? this.email,
      walletName: walletName ?? this.walletName,
      savedName: savedName ?? this.savedName,
      savedEmail: savedEmail ?? this.savedEmail,
      savedWalletName: savedWalletName ?? this.savedWalletName,
      walletId: walletId ?? this.walletId,
      isGoogleAccount: isGoogleAccount ?? this.isGoogleAccount,
      isEditing: isEditing ?? this.isEditing,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      loadFailed: loadFailed ?? this.loadFailed,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

@riverpod
class ProfileDraftNotifier extends _$ProfileDraftNotifier {
  @override
  ProfileDraft build() => const ProfileDraft();

  @override
  set state(ProfileDraft value) => super.state = value;
}

Future<void> loadProfile(WidgetRef ref) async {
  final current = ref.read(profileDraftProvider);
  if (current.isInitialized) return;
  ref.read(profileDraftProvider.notifier).state = current.copyWith(
    isInitialized: true,
  );

  try {
    final user = ref.read(currentUserProvider);
    final userId = ref.read(currentUserIdProvider);
    final database = ref.read(databaseHelperProvider);
    final savedName = await database.getSetting('profile_name_$userId');

    if (!ref.context.mounted) return;
    final defaultName = savedName?.isNotEmpty == true
        ? savedName!
        : (user?.displayName ?? '');
    final defaultEmail = user?.email ?? '';

    final wallets = await ref.read(walletsProvider.future);
    if (!ref.context.mounted) return;
    final selectedId = ref.read(selectedWalletIdProvider);
    final matching = wallets
        .where((wallet) => wallet.id == selectedId)
        .toList();
    final wallet = matching.isNotEmpty
        ? matching.first
        : (wallets.isNotEmpty ? wallets.first : null);

    ref.read(profileDraftProvider.notifier).state = ProfileDraft(
      name: defaultName,
      email: defaultEmail,
      walletName: wallet?.name ?? '',
      savedName: defaultName,
      savedEmail: defaultEmail,
      savedWalletName: wallet?.name ?? '',
      walletId: wallet?.id,
      isGoogleAccount: user != null,
      isInitialized: true,
      isLoading: false,
    );
  } catch (_) {
    if (ref.context.mounted) {
      ref.read(profileDraftProvider.notifier).state = const ProfileDraft(
        isInitialized: true,
        isLoading: false,
        loadFailed: true,
      );
    }
  }
}
