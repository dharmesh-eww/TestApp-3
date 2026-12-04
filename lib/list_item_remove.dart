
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
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB817D9),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFB817D9),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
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
  final bool unread;

  const InboxMessage({
    required this.id,
    required this.name,
    required this.subject,
    required this.description,
    this.unread = false,
  });
}

// -----------------------------------------------------------------------------
// DELETE PARTICLE MODEL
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

  final Map<int, GlobalKey> _itemKeys = {};

  final List<InboxMessage> _messages = [
    const InboxMessage(
      id: 1,
      name: 'Jeffrey Evans',
      subject: 'Re: Marketing Presentation',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
          'Suspendisse potenti. Nam suscipit.',
      unread: true,
    ),
    const InboxMessage(
      id: 2,
      name: 'Jordan Chow',
      subject: 'Re: Meeting Reminder for Tuesday',
      description:
          'Vestibulum consectetur augue non lacus vulputate '
          'mattis. Sed vitae neque.',
      unread: true,
    ),
    const InboxMessage(
      id: 3,
      name: 'Katherine Woodward',
      subject: 'Re: Project Update',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
          'Vestibulum ante ipsum.',
    ),
    const InboxMessage(
      id: 4,
      name: 'Maddie Tooney',
      subject: 'Daily Report for Tuesday, October 30',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
          'Donec tincidunt.',
      unread: true,
    ),
    const InboxMessage(
      id: 5,
      name: 'Tania Cloutier',
      subject: 'Re: Important Notification',
      description:
          'Vestibulum consectetur augue non lacus vulputate '
          'mattis. Sed vitae neque.',
      unread: true,
    ),
    const InboxMessage(
      id: 6,
      name: 'Daniel Song',
      subject: 'Possible User Attendance',
      description:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
          'Suspendisse potenti.',
    ),
  ];

  final List<Particle> _particles = [];

  late final AnimationController _particleController;

  int _nextId = 7;

  bool _isDeleting = false;

  static const List<Color> _particleColors = [
    Color(0xFFD946EF),
    Color(0xFFB026FF),
    Color(0xFF8B5CF6),
    Color(0xFF00BFEA),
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

  void _createParticles(Size itemSize) {
    final width = itemSize.width;
    final height = itemSize.height;
    final random = math.Random();

    _particles.clear();

    for (int i = 0; i < 260; i++) {
      final x = random.nextDouble() * width;
      final y = random.nextDouble() * height;
      final progressY = y / height;

      final delay = (1 - progressY) * 0.58 +
          random.nextDouble() * 0.12;

      final velocityX = (random.nextDouble() - 0.5) * 75;
      final velocityY = -(25 + random.nextDouble() * 85);

      _particles.add(
        Particle(
          position: Offset(x, y),
          velocity: Offset(velocityX, velocityY),
          size: 0.7 + random.nextDouble() * 1.2,
          delay: delay,
          color: _particleColors[
              random.nextInt(_particleColors.length)],
        ),
      );
    }

    _isDeleting = true;
  }

  // ---------------------------------------------------------------------------
  // DELETE MESSAGE
  // ---------------------------------------------------------------------------

  void _deleteMessage(int index) {
    if (_isDeleting || index < 0 || index >= _messages.length) {
      return;
    }

    final removedMessage = _messages[index];
    final itemContext = _itemKeys[removedMessage.id]?.currentContext;
    final itemObject = itemContext?.findRenderObject();

    if (itemObject is! RenderBox) return;

    final itemSize = itemObject.size;

    _createParticles(itemSize);

    _messages.removeAt(index);
    _itemKeys.remove(removedMessage.id);

    _listKey.currentState?.removeItem(
      index,
      (context, animation) {
        final collapseAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOutCubic,
        );

        return SizeTransition(
          sizeFactor: collapseAnimation,
          axisAlignment: -1,
          child: SizedBox(
            height: itemSize.height,
            child: AnimatedBuilder(
              animation: _particleController,
              builder: (context, child) {
                final progress = _particleController.value;

                return Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    ClipPath(
                      clipper: BottomToTopClipper(
                        progress: progress,
                      ),
                      child: _buildMessageCard(
                        removedMessage,
                        showDelete: false,
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: ParticlePainter(
                            particles: _particles,
                            progress: progress,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
      duration: const Duration(milliseconds: 950),
    );

    _particleController.forward(from: 0);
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
      color: Colors.white,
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
              Text(
                'Delete',
                style: TextStyle(color: Color(0xFF292942)),
              ),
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
      padding: const EdgeInsets.fromLTRB(18, 15, 14, 15),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFECEEF3),
            width: 1,
          ),
        ),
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
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: message.unread
                    ? const Color(0xFFB817D9)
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
                    color: const Color(0xFF25253A),
                    fontSize: 14,
                    fontWeight: message.unread
                        ? FontWeight.bold
                        : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF55566A),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF85869A),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const FavoriteButton(),
          if (showDelete)
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              iconSize: 18,
              icon: const Icon(
                Icons.more_vert,
                color: Color(0xFF85869A),
                size: 19,
              ),
              color: Colors.white,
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
                      Text(
                        'Delete',
                        style: TextStyle(
                          color: Color(0xFF292942),
                        ),
                      ),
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
          child: _buildMessageCard(message),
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
      backgroundColor: const Color(0xFFF5F6FA),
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
      body: AnimatedList(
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
// FAVOURITE BUTTON WITH HEART + PARTICLE ANIMATION
// -----------------------------------------------------------------------------

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _scaleAnimation;
  late final Animation<double> _rotationAnimation;

  bool _isFavorite = false;

  final List<FavoriteParticle> _particles = [];

  static const Color _favoriteColor = Color(0xFFFF477E);

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.65,
          end: 1.35,
        ).chain(
          CurveTween(curve: Curves.easeOutBack),
        ),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.35,
          end: 1.0,
        ).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 55,
      ),
    ]).animate(_controller);

    _rotationAnimation = Tween<double>(
      begin: -0.18,
      end: 0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _particles.clear();
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // CREATE FAVOURITE PARTICLES
  // ---------------------------------------------------------------------------

  void _createFavoriteParticles() {
    final random = math.Random();

    _particles.clear();

    for (int i = 0; i < 12; i++) {
      final angle = (math.pi * 2 / 12) * i +
          (random.nextDouble() - 0.5) * 0.35;

      final speed = 15 + random.nextDouble() * 13;

      _particles.add(
        FavoriteParticle(
          velocity: Offset(
            math.cos(angle) * speed,
            math.sin(angle) * speed,
          ),
          size: 1.2 + random.nextDouble() * 1.5,
          color: i.isEven
              ? _favoriteColor
              : const Color(0xFFFFB5CA),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // TOGGLE FAVOURITE
  // ---------------------------------------------------------------------------

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
      _createFavoriteParticles();
    });

    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleFavorite,
      child: SizedBox(
        width: 34,
        height: 34,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: FavoriteParticlePainter(
                      particles: _particles,
                      progress: _controller.value,
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: _rotationAnimation.value,
                  child: Transform.scale(
                    scale: _controller.isAnimating
                        ? _scaleAnimation.value
                        : 1,
                    child: Icon(
                      _isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: _isFavorite
                          ? _favoriteColor
                          : const Color(0xFF9A9BAA),
                      size: 19,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// FAVOURITE PARTICLE MODEL
// -----------------------------------------------------------------------------

class FavoriteParticle {
  final Offset velocity;
  final double size;
  final Color color;

  const FavoriteParticle({
    required this.velocity,
    required this.size,
    required this.color,
  });
}

// -----------------------------------------------------------------------------
// FAVOURITE PARTICLE PAINTER
// -----------------------------------------------------------------------------

class FavoriteParticlePainter extends CustomPainter {
  final List<FavoriteParticle> particles;
  final double progress;

  FavoriteParticlePainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (particles.isEmpty || progress <= 0) return;

    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final movement = Curves.easeOutCubic.transform(
      progress,
    );

    final fade = (1 - progress).clamp(0.0, 1.0);

    final paint = Paint()
      ..style = PaintingStyle.fill;

    for (final particle in particles) {
      final position = center + particle.velocity * movement;

      final particleSize =
          particle.size * (1 - progress * 0.55);

      if (particleSize <= 0 || fade <= 0) continue;

      paint
        ..color = particle.color.withOpacity(fade * 0.35)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          3,
        );

      canvas.drawCircle(
        position,
        particleSize * 1.8,
        paint,
      );

      paint
        ..color = particle.color.withOpacity(fade)
        ..maskFilter = null;

      canvas.drawCircle(
        position,
        particleSize,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant FavoriteParticlePainter oldDelegate,
  ) {
    return oldDelegate.progress != progress ||
        oldDelegate.particles != particles;
  }
}

// -----------------------------------------------------------------------------
// BOTTOM-TO-TOP CLIPPER
// -----------------------------------------------------------------------------

class BottomToTopClipper extends CustomClipper<Path> {
  final double progress;

  const BottomToTopClipper({
    required this.progress,
  });

  @override
  Path getClip(Size size) {
    final visibleHeight =
        size.height * (1 - progress.clamp(0.0, 1.0));

    return Path()
      ..addRect(
        Rect.fromLTWH(
          0,
          0,
          size.width,
          visibleHeight,
        ),
      );
  }

  @override
  bool shouldReclip(
    covariant BottomToTopClipper oldClipper,
  ) {
    return oldClipper.progress != progress;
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

    canvas.clipRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(4),
      ),
    );

    final paint = Paint()
      ..style = PaintingStyle.fill;

    for (final particle in particles) {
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

      final dx = particle.position.dx +
          particle.velocity.dx * movement;

      final dy = particle.position.dy +
          particle.velocity.dy * movement -
          12 * movement * movement;

      final position = Offset(dx, dy);

      final particleSize =
          particle.size * (1 - movement * 0.7);

      if (particleSize <= 0 || fade <= 0) continue;

      paint
        ..color = particle.color.withOpacity(fade * 0.35)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          3,
        );

      canvas.drawCircle(
        position,
        particleSize * 2,
        paint,
      );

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