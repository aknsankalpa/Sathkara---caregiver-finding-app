import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/chat_service.dart';

/// Overlays a red unread-message count on the top-right of [child] (the
/// profile picture on a dashboard). Hidden at 0.
class MessageUnreadBadge extends StatefulWidget {
  final String role; // 'patient' | 'caregiver'
  final Widget child;

  const MessageUnreadBadge({super.key, required this.role, required this.child});

  @override
  State<MessageUnreadBadge> createState() => _MessageUnreadBadgeState();
}

/// Live total of unread messages, handed to [builder] — for places that need
/// the number itself (e.g. a Messages row in a profile menu) rather than an
/// overlay on an avatar.
class MessageUnreadCountBuilder extends StatefulWidget {
  final String role; // 'patient' | 'caregiver'
  final Widget Function(BuildContext context, int count) builder;

  const MessageUnreadCountBuilder({super.key, required this.role, required this.builder});

  @override
  State<MessageUnreadCountBuilder> createState() => _MessageUnreadCountBuilderState();
}

class _MessageUnreadCountBuilderState extends State<MessageUnreadCountBuilder> {
  Stream<int>? _total;

  @override
  void initState() {
    super.initState();
    final uid = AuthService.currentUser?.uid;
    if (uid != null) {
      _total = ChatService.totalUnreadStream(uid: uid, role: widget.role);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_total == null) return widget.builder(context, 0);
    return StreamBuilder<int>(
      stream: _total,
      builder: (context, snap) => widget.builder(context, snap.data ?? 0),
    );
  }
}

/// Red count pill, hidden at 0.
class UnreadCountPill extends StatelessWidget {
  final int count;
  const UnreadCountPill({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      constraints: const BoxConstraints(minWidth: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444),
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Quattrocento Sans',
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MessageUnreadBadgeState extends State<MessageUnreadBadge> {
  Stream<int>? _total;

  @override
  void initState() {
    super.initState();
    final uid = AuthService.currentUser?.uid;
    if (uid != null) {
      _total = ChatService.totalUnreadStream(uid: uid, role: widget.role);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_total == null) return widget.child;
    return StreamBuilder<int>(
      stream: _total,
      builder: (context, snap) {
        final count = snap.data ?? 0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            widget.child,
            if (count > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  constraints: const BoxConstraints(minWidth: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Quattrocento Sans',
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
