import 'package:flutter/material.dart';
import '../../../buyer/presentation/widgets/notifications_sheet.dart';
import '../../../chat/presentation/screens/chat_inbox_screen.dart';
import 'user_profile_sheet.dart';

class HomeHeader extends StatelessWidget {
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onClearSearch;
  final List<String>? roles;
  final VoidCallback? onProfileTap;
  final int unreadNotificationsCount;
  final Future<void> Function()? onNotificationsTap;

  const HomeHeader({
    super.key,
    this.searchController,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onClearSearch,
    this.roles,
    this.onProfileTap,
    this.unreadNotificationsCount = 0,
    this.onNotificationsTap,
  });

  static const Color primaryCyan = Color(0xFF00C6D4);
  static const Color accentPink = Color(0xFFFF2D7A);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: const BoxDecoration(
        color: primaryCyan,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  if (onProfileTap != null) {
                    onProfileTap!();
                  } else {
                    UserProfileSheet.show(context, roles: roles ?? []);
                  }
                },
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.2),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),

              const Spacer(),

              const Text(
                'ZoGo',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),

              const Spacer(),

              IconButton(
                onPressed: () {
                  final isSeller = (roles ?? []).any((r) => r.toUpperCase() == 'SEL');
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatInboxScreen(currentUserRole: isSeller ? 'seller' : 'buyer'),
                    ),
                  );
                },
                padding: const EdgeInsets.only(right: 14),
                constraints: const BoxConstraints(),
                tooltip: 'In-App Messages',
                icon: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),

              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    onPressed: () {
                      if (onNotificationsTap != null) {
                        onNotificationsTap!();
                      } else {
                        NotificationsSheet.show(context);
                      }
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: Colors.white,
                      size: 27,
                    ),
                  ),
                  if (unreadNotificationsCount > 0)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: accentPink,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: primaryCyan,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          unreadNotificationsCount > 99 ? '99+' : '$unreadNotificationsCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          Container(
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              onSubmitted: onSearchSubmitted,
              decoration: InputDecoration(
                hintText: 'Search location, property, reference...',
                hintStyle: const TextStyle(
                  color: Color(0xFF9AA3AF),
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: primaryCyan,
                ),
                suffixIcon: (searchController != null && searchController!.text.isNotEmpty)
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18, color: Colors.grey),
                        onPressed: onClearSearch,
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
