import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const InboxApp());
}

class InboxApp extends StatelessWidget {
  const InboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const InboxScreen(),
    );
  }
}

// -----------------------------------------------------------------------------
// MODEL
// -----------------------------------------------------------------------------

class InboxMessage {
  final int id;
  final String name;
  final String subject;
  final String description;
  final String time;
  final bool unread;
  final bool starred;

  const InboxMessage({
    required this.id,
    required this.name,
    required this.subject,
    required this.description,
    required this.time,
    this.unread = false,
    this.starred = false,
  });
}

// -----------------------------------------------------------------------------
// PARTICLE MODEL
// -----------------------------------------------------------------------------

class Particle {
  final Offset position;
  final Offset velocity;
  final double size;
  final double delay;
  final Color color;

  const Particle({
    required this.position,
    required this.velocity,
    required this.size,
    required this.delay,
    required this.color,
  });
}

// -----------------------------------------------------------------------------
// INBOX SCREEN
// -----------------------------------------------------------------------------

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<AnimatedListState> _listKey =
      GlobalKey<AnimatedListState>();

  final GlobalKey _stackKey = GlobalKey();

  final Map<int, GlobalKey> _itemKeys = {};

  final List<InboxMessage> _messages = [
    const InboxMessage(
      id: 1,
      name: 'Jeffrey Evans',
      subject: 'Re: Marketing Presentation',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
          'Suspendisse potenti. Nam suscipit.',
      time: '11:45 PM',
      unread: true,
      starred: true,
    ),
    const InboxMessage(
      id: 2,
      name: 'Jordan Chow',
      subject: 'Re: Meeting Reminder for Tuesday',
      description:
          'Vestibulum consectetur augue non lacus vulputate '
          'mattis. Sed vitae neque.',
      time: '11:45 PM',
      unread: true,
      starred: true,
    ),
    const InboxMessage(
      id: 3,
      name: 'Katherine Woodward',
      subject: 'Re: Project Update',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
          'Vestibulum ante ipsum.',
      time: '11:45 PM',
    ),
    const InboxMessage(
      id: 4,
      name: 'Maddie Tooney',
      subject: 'Daily Report for Tuesday, October 30',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
          'Donec tincidunt.',
      time: '11:45 PM',
      unread: true,
    ),
    const InboxMessage(
      id: 5,
      name: 'Tania Cloutier',
      subject: 'Re: Important Notification',
      description:
          'Vestibulum consectetur augue non lacus vulputate '
          'mattis. Sed vitae neque.',
      time: '11:45 PM',
      unread: true,
    ),
    const InboxMessage(
      id: 6,
      name: 'Daniel Song',
      subject: 'Possible User Attendance',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
          'Suspendisse potenti.',
      time: '11:45 PM',
    ),
  ];

  final List<Particle> _particles = [];

  late final AnimationController _particleController;

  Rect? _particleRect;

  int _nextId = 7;

  bool _isDeleting = false;

  static const List<Color> _particleColors = [
    Color(0xFFD946EF),
    Color(0xFFB026FF),
    Color(0xFF8B5CF6),
    Color(0xFF00D4FF),
    Color(0xFFFFFFFF),
  ];

  @override
  void initState() {
    super.initState();

    for (final message in _messages) {
      _itemKeys[message.id] = GlobalKey();
    }

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    _particleController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _particles.clear();
          _particleRect = null;
          _isDeleting = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // ADD MESSAGE
  // ---------------------------------------------------------------------------

  void _addMessage() {
    if (_isDeleting) return;

    final message = InboxMessage(
      id: _nextId,
      name: 'New User $_nextId',
      subject: 'New message notification',
      description: 'This is a newly added inbox message.',
      time: 'Now',
      unread: true,
    );

    _nextId++;

    final index = _messages.length;

    _messages.insert(index, message);
    _itemKeys[message.id] = GlobalKey();

    _listKey.currentState?.insertItem(
      index,
      duration: const Duration(milliseconds: 550),
    );
  }

  // ---------------------------------------------------------------------------
  // CREATE BOTTOM-TO-TOP PARTICLES
  // ---------------------------------------------------------------------------

  void _createParticles(InboxMessage message) {
    final itemContext = _itemKeys[message.id]?.currentContext;
    final stackContext = _stackKey.currentContext;

    if (itemContext == null || stackContext == null) return;

    final itemObject = itemContext.findRenderObject();
    final stackObject = stackContext.findRenderObject();

    if (itemObject is! RenderBox || stackObject is! RenderBox) {
      return;
    }

    final globalPosition = itemObject.localToGlobal(Offset.zero);
    final localPosition = stackObject.globalToLocal(globalPosition);

    final width = itemObject.size.width;
    final height = itemObject.size.height;

    final random = math.Random();

    _particleRect = Rect.fromLTWH(
      localPosition.dx,
      localPosition.dy,
      width,
      height,
    );

    _particles.clear();

    // Each particle starts according to its vertical position.
    // Bottom particles start first, creating a bottom-to-top dissolve.
    for (int i = 0; i < 260; i++) {
      final x = random.nextDouble() * width;
      final y = random.nextDouble() * height;

      final progressY = y / height;
      // Bottom particles (larger y) start first; top particles start last.
      final delay = (1 - progressY) * 0.58 +
          random.nextDouble() * 0.12;

      // Particles rise upwards with a subtle horizontal drift.
      final velocityX = (random.nextDouble() - 0.5) * 75;
      final velocityY = -(25 + random.nextDouble() * 85);

      _particles.add(
        Particle(
          position: Offset(x, y),
          velocity: Offset(velocityX, velocityY),
          size: 1.0 + random.nextDouble() * 2.2,
          delay: delay,
          color: _particleColors[
              random.nextInt(_particleColors.length)],
        ),
      );
    }

    _isDeleting = true;

    setState(() {});

    _particleController.forward(from: 0);
  }

  // ---------------------------------------------------------------------------
  // DELETE MESSAGE
  // ---------------------------------------------------------------------------

  void _deleteMessage(int index) {
    if (_isDeleting || index < 0 || index >= _messages.length) {
      return;
    }

    final removedMessage = _messages[index];

    // Generate particles before removing the item.
    _createParticles(removedMessage);

    _messages.removeAt(index);
    _itemKeys.remove(removedMessage.id);

    _listKey.currentState?.removeItem(
      index,
      (context, animation) {
        final collapseAnimation = CurvedAnimation(
          parent: animation,
          curve: const Interval(
            0.05,
            1.0,
            curve: Curves.easeInOutCubic,
          ),
        );

        return SizeTransition(
          sizeFactor: collapseAnimation,
          axisAlignment: -1,
          child: FadeTransition(
            opacity: animation,
            child: _buildMessageCard(
              removedMessage,
              showDelete: false,
            ),
          ),
        );
      },
      duration: const Duration(milliseconds: 950),
    );
  }

  // ---------------------------------------------------------------------------
  // LONG PRESS POPUP MENU
  // ---------------------------------------------------------------------------

  Future<void> _showMessageMenu(
    InboxMessage message,
    Offset globalPosition,
  ) async {
    if (_isDeleting) return;

    final overlay = Overlay.of(context);
    final renderBox =
        overlay.context.findRenderObject() as RenderBox;

    final localPosition = renderBox.globalToLocal(globalPosition);

    final result = await showMenu<String>(
      context: context,
      color: const Color(0xFF292942),
      position: RelativeRect.fromLTRB(
        localPosition.dx,
        localPosition.dy,
        renderBox.size.width - localPosition.dx,
        renderBox.size.height - localPosition.dy,
      ),
      items: const [
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(
                Icons.delete_outline,
                color: Colors.redAccent,
                size: 20,
              ),
              SizedBox(width: 10),
              Text('Delete'),
            ],
          ),
        ),
      ],
    );

    if (!mounted || result != 'delete') return;

    final index = _messages.indexWhere(
      (item) => item.id == message.id,
    );

    if (index != -1) {
      _deleteMessage(index);
    }
  }

  // ---------------------------------------------------------------------------
  // MESSAGE CARD
  // ---------------------------------------------------------------------------

  Widget _buildMessageCard(
    InboxMessage message, {
    bool showDelete = true,
  }) {
    return Container(
      key: _itemKeys[message.id],
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 13, 14, 13),
      decoration: const BoxDecoration(
        color: Color(0xFF22223E),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: 5,
              right: 10,
            ),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: message.unread
                    ? const Color(0xFFD42BFF)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: message.unread
                        ? FontWeight.bold
                        : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFD0CDE0),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF9998B5),
                    fontSize: 10,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                message.time,
                style: const TextStyle(
                  color: Color(0xFFD0CDE0),
                  fontSize: 9,
                ),
              ),
              const SizedBox(height: 9),
              Icon(
                message.starred
                    ? Icons.star
                    : Icons.star_border,
                color: message.starred
                    ? const Color(0xFF77D9E9)
                    : Colors.white38,
                size: 17,
              ),
            ],
          ),
          if (showDelete)
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              iconSize: 17,
              icon: const Icon(
                Icons.more_vert,
                color: Colors.white54,
                size: 17,
              ),
              color: const Color(0xFF292942),
              onSelected: (value) {
                if (value == 'delete') {
                  final index = _messages.indexWhere(
                    (item) => item.id == message.id,
                  );

                  if (index != -1) {
                    _deleteMessage(index);
                  }
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ANIMATED MESSAGE
  // ---------------------------------------------------------------------------

  Widget _buildAnimatedMessage(
    InboxMessage message,
    Animation<double> animation,
  ) {
    return FadeTransition(
      opacity: animation,
      child: SizeTransition(
        sizeFactor: CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ),
        axisAlignment: -1,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPressStart: (details) {
            _showMessageMenu(
              message,
              details.globalPosition,
            );
          },
          // Swipe gestures are intentionally disabled.
          child: _buildMessageCard(message),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PARTICLE OVERLAY
  // ---------------------------------------------------------------------------

  Widget _buildParticleOverlay() {
    final rect = _particleRect;

    if (rect == null) {
      return const SizedBox.shrink();
    }

    return Positioned(
      left: rect.left,
      top: rect.top,
      width: rect.width,
      height: rect.height,
      child: IgnorePointer(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _particleController,
              builder: (context, child) {
                return CustomPaint(
                  size: Size(rect.width, rect.height),
                  painter: ParticlePainter(
                    particles: _particles,
                    progress: _particleController.value,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF17172F),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB817D9),
        elevation: 0,
        titleSpacing: 0,
        leading: const Icon(
          Icons.menu,
          color: Colors.white,
        ),
        title: const Text(
          'Inbox',
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _addMessage,
            icon: const Icon(
              Icons.add,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: Stack(
        key: _stackKey,
        clipBehavior: Clip.hardEdge,
        children: [
          AnimatedList(
            key: _listKey,
            initialItemCount: _messages.length,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (context, index, animation) {
              final message = _messages[index];

              return _buildAnimatedMessage(
                message,
                animation,
              );
            },
          ),
          // Particle animation only inside deleted item.
          _buildParticleOverlay(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addMessage,
        backgroundColor: const Color(0xFFB817D9),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// BOTTOM-TO-TOP PARTICLE PAINTER
// -----------------------------------------------------------------------------

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;

  ParticlePainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    // Keep all particles inside the item's bounds.
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(4),
      ),
    );

    final paint = Paint()
      ..style = PaintingStyle.fill;

    for (final particle in particles) {
      // Each particle starts according to its vertical position.
      final localProgress = (
        (progress - particle.delay) /
        (1 - particle.delay)
      ).clamp(0.0, 1.0);

      if (localProgress <= 0) continue;

      final movement = Curves.easeOutCubic.transform(
        localProgress,
      );

      final fade = (
        1 - Curves.easeInCubic.transform(localProgress)
      ).clamp(0.0, 1.0);

      // Particles rise from the bottom towards the top.
      final dx = particle.position.dx +
          particle.velocity.dx * movement;

      final dy = particle.position.dy +
          particle.velocity.dy * movement -
          12 * movement * movement;

      final position = Offset(dx, dy);

      final particleSize = particle.size *
          (1 - movement * 0.7);

      if (particleSize <= 0 || fade <= 0) continue;

      // Outer glowing particle.
      paint
        ..color = particle.color.withOpacity(fade * 0.35)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          3,
        );

      canvas.drawCircle(
        position,
        particleSize * 2.0,
        paint,
      );

      // Particle core.
      paint
        ..color = particle.color.withOpacity(fade)
        ..maskFilter = null;

      canvas.drawCircle(
        position,
        particleSize,
        paint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant ParticlePainter oldDelegate,
  ) {
    return oldDelegate.progress != progress ||
        oldDelegate.particles != particles;
  }
}
