import 'package:flutter/material.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/widgets/server_config_dialog.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/screens/get_started_screen.dart';
import '../../../seller/presentation/screens/seller_activation_screen.dart';
import '../../../admin/presentation/screens/admin_property_queue_screen.dart';

class UserProfileSheet extends StatelessWidget {
  final List<String> roles;
  final VoidCallback? onRolesUpdated;
  final Future<bool> Function()? onActivateSeller;

  const UserProfileSheet({
    super.key,
    required this.roles,
    this.onRolesUpdated,
    this.onActivateSeller,
  });

  static const Color primaryCyan = Color(0xFF00C6D4);
  static const Color purpleAccent = Color(0xFF6366F1);
  static const Color darkSlate = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFFF8FAFC);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);

  static Future<void> show(
    BuildContext context, {
    required List<String> roles,
    VoidCallback? onRolesUpdated,
    Future<bool> Function()? onActivateSeller,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => UserProfileSheet(
        roles: roles,
        onRolesUpdated: onRolesUpdated,
        onActivateSeller: onActivateSeller,
      ),
    );
  }

  Future<void> _showLanguagePicker(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return ListenableBuilder(
          listenable: LocaleController.instance,
          builder: (context, _) {
            final currentCode = LocaleController.instance.currentCode;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.chooseLanguage,
                      style: const TextStyle(
                        color: textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...LocaleController.supportedOptions.map((option) {
                      final isSelected = option.code == currentCode;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primaryCyan.withValues(alpha: 0.1)
                              : cardDark,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? primaryCyan
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          leading: Icon(
                            Icons.language_rounded,
                            color: isSelected ? primaryCyan : textMuted,
                            size: 20,
                          ),
                          title: Text(
                            option.nativeLabel,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: primaryCyan,
                                  size: 20,
                                )
                              : null,
                          onTap: () async {
                            await LocaleController.instance.setLocale(
                              Locale(option.code),
                            );
                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                            }
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: darkSlate,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x1F0F172A),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // Sheet Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryCyan.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.person_rounded, color: primaryCyan, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.userAccountProfile,
                      style: const TextStyle(
                        color: textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: textMuted),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFFE2E8F0), height: 24),

            // Content
            Expanded(
              child: FutureBuilder<Map<String, String>>(
                future: SecureStorageService().getUserProfile(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: primaryCyan),
                    );
                  }

                  final profile = snapshot.data ?? {};
                  final firstName = profile['firstName'] ?? '';
                  final lastName = profile['lastName'] ?? '';
                  final email = profile['email'] ?? '';
                  final phone = profile['phoneNumber'] ?? profile['phone'] ?? '';
                  final fullName = ('$firstName $lastName').trim().isNotEmpty
                      ? ('$firstName $lastName').trim()
                      : 'ZoGo Member';

                  final hasSeller = roles.any((r) => r.toUpperCase() == 'SEL');
                  final isAgent = roles.any((r) => r.toUpperCase() == 'AGT');
                  final isAdmin = roles.any((r) => r.toUpperCase() == 'ADM' || r.toLowerCase() == 'admin');

                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    children: [
                      // Avatar Card
                      Center(
                        child: Stack(
                          children: [
                            Container(
                              width: 86,
                              height: 86,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [primaryCyan, purpleAccent],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: primaryCyan.withValues(alpha: 0.35),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  fullName.isNotEmpty ? fullName[0].toUpperCase() : 'Z',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: darkSlate, width: 2),
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      Center(
                        child: Text(
                          fullName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),

                      if (email.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Center(
                          child: Text(
                            email,
                            style: const TextStyle(
                              fontSize: 13,
                              color: textMuted,
                            ),
                          ),
                        ),
                      ],

                      if (phone.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Center(
                          child: Text(
                            phone,
                            style: const TextStyle(
                              fontSize: 12,
                              color: primaryCyan,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // Roles Badges
                      Center(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: roles.map((r) {
                            final code = r.toUpperCase();
                            String label = code;
                            Color chipColor = cardDark;
                            Color textColor = textMuted;

                            if (code == 'ADM' || code == 'ADMIN') {
                              label = 'Admin';
                              chipColor = Colors.redAccent.withValues(alpha: 0.12);
                              textColor = Colors.redAccent;
                            } else if (code == 'AGT') {
                              label = 'Realtor Agent';
                              chipColor = primaryCyan.withValues(alpha: 0.14);
                              textColor = const Color(0xFF0891B2);
                            } else if (code == 'SEL') {
                              label = 'Verified Seller';
                              chipColor = purpleAccent.withValues(alpha: 0.14);
                              textColor = purpleAccent;
                            } else if (code == 'BYR') {
                              label = 'Buyer';
                              chipColor = const Color(0xFFF1F5F9);
                              textColor = textPrimary;
                            }

                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: chipColor,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: textColor.withValues(alpha: 0.25)),
                              ),
                              child: Text(
                                label,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Seller Activation Promotion if not already seller
                      if (!hasSeller && !isAgent && !isAdmin)
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                purpleAccent.withValues(alpha: 0.1),
                                primaryCyan.withValues(alpha: 0.08),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: purpleAccent.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: purpleAccent.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.storefront_rounded, color: purpleAccent, size: 22),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Become a Seller',
                                      style: TextStyle(
                                        color: textPrimary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Publish properties and connect with certified realtors.',
                                      style: TextStyle(
                                        color: textMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: purpleAccent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SellerActivationScreen(
                                        onActivateSeller: onActivateSeller ?? () async => false,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Activate', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),

                      // Admin / Agent Review Queue Section
                      if (isAdmin || isAgent)
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: primaryCyan.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: primaryCyan.withValues(alpha: 0.35)),
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: primaryCyan.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.admin_panel_settings_rounded, color: primaryCyan, size: 22),
                            ),
                            title: const Text(
                              'Listing Approval Queue',
                              style: TextStyle(color: textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            subtitle: const Text(
                              'Review, approve & publish seller listings',
                              style: TextStyle(color: textMuted, fontSize: 11),
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios_rounded, color: primaryCyan, size: 14),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AdminPropertyQueueScreen(),
                                ),
                              );
                            },
                          ),
                        ),

                      // App Preferences Section
                      Container(
                        decoration: BoxDecoration(
                          color: cardDark,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            ListenableBuilder(
                              listenable: LocaleController.instance,
                              builder: (context, _) {
                                final currentOption = LocaleController
                                    .supportedOptions
                                    .firstWhere(
                                      (o) =>
                                          o.code ==
                                          LocaleController.instance.currentCode,
                                      orElse: () =>
                                          LocaleController.supportedOptions.first,
                                    );
                                return ListTile(
                                  leading: const Icon(
                                    Icons.language_rounded,
                                    color: primaryCyan,
                                    size: 20,
                                  ),
                                  title: Text(
                                    l10n.selectLanguage,
                                    style: const TextStyle(
                                      color: textPrimary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    currentOption.nativeLabel,
                                    style: const TextStyle(
                                      color: textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                    color: textMuted,
                                  ),
                                  onTap: () => _showLanguagePicker(context),
                                );
                              },
                            ),
                            const Divider(color: Color(0xFFE2E8F0), height: 1),
                            ListTile(
                              leading: const Icon(Icons.notifications_none_rounded, color: primaryCyan, size: 20),
                              title: Text(l10n.notifications, style: const TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                              subtitle: Text(l10n.notificationsSubtitle, style: const TextStyle(color: textMuted, fontSize: 11)),
                              trailing: const Icon(Icons.chevron_right_rounded, color: textMuted),
                              onTap: () {
                                Navigator.pop(context);
                              },
                            ),
                            const Divider(color: Color(0xFFE2E8F0), height: 1),
                            ListTile(
                              leading: const Icon(Icons.security_rounded, color: Color(0xFF10B981), size: 20),
                              title: Text(l10n.privacySecurity, style: const TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                              subtitle: Text(l10n.privacySecuritySubtitle, style: const TextStyle(color: textMuted, fontSize: 11)),
                              trailing: const Icon(Icons.chevron_right_rounded, color: textMuted),
                              onTap: () {},
                            ),
                            const Divider(color: Color(0xFFE2E8F0), height: 1),
                            ListTile(
                              leading: const Icon(Icons.dns_rounded, color: primaryCyan, size: 20),
                              title: Text(l10n.serverEnvironment, style: const TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                              subtitle: Text(ApiConstants.baseUrl, style: const TextStyle(color: textMuted, fontSize: 11, fontFamily: 'monospace')),
                              trailing: const Icon(Icons.chevron_right_rounded, color: textMuted),
                              onTap: () {
                                ServerConfigDialog.show(context);
                              },
                            ),
                            const Divider(color: Color(0xFFE2E8F0), height: 1),
                            ListTile(
                              leading: const Icon(Icons.help_outline_rounded, color: Color(0xFFD97706), size: 20),
                              title: Text(l10n.helpSupport, style: const TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                              subtitle: Text(l10n.helpSupportSubtitle, style: const TextStyle(color: textMuted, fontSize: 11)),
                              trailing: const Icon(Icons.chevron_right_rounded, color: textMuted),
                              onTap: () {},
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Log out button
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
                          title: Text(
                            l10n.signOut,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(l10n.signOutSubtitle, style: const TextStyle(color: textMuted, fontSize: 11)),
                          onTap: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                title: Text(l10n.logOutTitle, style: const TextStyle(color: textPrimary, fontWeight: FontWeight.bold)),
                                content: Text(l10n.logOutConfirm, style: const TextStyle(color: textMuted)),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: Text(l10n.cancel, style: const TextStyle(color: textMuted)),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: Text(l10n.logOutTitle),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              final savedLocale = LocaleController.instance.currentCode;
                              final storage = SecureStorageService();
                              await storage.clearAll();
                              await storage.saveLocaleCode(savedLocale);
                              if (context.mounted) {
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(builder: (_) => const GetStartedScreen()),
                                  (route) => false,
                                );
                              }
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
