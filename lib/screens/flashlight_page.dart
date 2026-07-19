import 'dart:async';
import 'package:flutter/material.dart';
import 'package:torch_light/torch_light.dart';

class FlashlightPage extends StatefulWidget {
  const FlashlightPage({super.key});

  @override
  State<FlashlightPage> createState() => _FlashlightPageState();
}

class _FlashlightPageState extends State<FlashlightPage> {
  bool _isFlashOn = false;
  bool _isSosMode = false; // false = Steady, true = SOS
  bool _sosActive = false; // controls the SOS blink loop
  bool _lightLit = false; // true exactly while the torch is physically lit —
  // drives the lens/icon glow so it blinks in sync with the real flashlight

  // SOS morse timing (ms)
  static const int _dot = 200;
  static const int _dash = 600;
  static const int _gap = 200; // gap between symbols
  static const int _letterGap = 500; // gap between letters (short/long/short)
  static const int _cycleGap = 1200; // pause before repeating S-O-S

  Future<void> _toggleFlashlight() async {
    if (_isFlashOn) {
      _showPaymentDialog();
      return;
    }

    if (_isSosMode) {
      _startSos();
      return;
    }

    try {
      await TorchLight.enableTorch();

      setState(() {
        _isFlashOn = true;
        _lightLit = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Flashlight Error: $e")));
    }
  }

  Future<void> _startSos() async {
    setState(() {
      _isFlashOn = true;
      _sosActive = true;
    });

    try {
      while (_sosActive && mounted) {
        await _blinkPattern([_dot, _dot, _dot]); // S
        if (!_sosActive || !mounted) break;
        await Future.delayed(const Duration(milliseconds: _letterGap));

        await _blinkPattern([_dash, _dash, _dash]); // O
        if (!_sosActive || !mounted) break;
        await Future.delayed(const Duration(milliseconds: _letterGap));

        await _blinkPattern([_dot, _dot, _dot]); // S
        if (!_sosActive || !mounted) break;

        await Future.delayed(const Duration(milliseconds: _cycleGap));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Flashlight Error: $e")));
      }
    } finally {
      await TorchLight.disableTorch();
      if (mounted) {
        setState(() => _lightLit = false);
      }
    }
  }

  // Blinks the torch on/off for each duration in [symbols], separated by
  // short gaps. Bails out early if SOS gets cancelled mid-sequence.
  Future<void> _blinkPattern(List<int> symbols) async {
    for (final duration in symbols) {
      if (!_sosActive || !mounted) return;
      await TorchLight.enableTorch();
      setState(() => _lightLit = true);
      await Future.delayed(Duration(milliseconds: duration));
      if (!_sosActive || !mounted) return;
      await TorchLight.disableTorch();
      setState(() => _lightLit = false);
      await Future.delayed(const Duration(milliseconds: _gap));
    }
  }

  Future<void> _showPaymentDialog() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF171717),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .45),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
            border: Border.all(color: Colors.white10),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),

                const SizedBox(height: 28),

                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.green.withValues(alpha: .12),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: Colors.greenAccent,
                    size: 40,
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  "Flashlight Pro",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Unlock the ability to turn off your flashlight.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
                ),

                const SizedBox(height: 30),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .04),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.flashlight_on_rounded,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          "Turn Flashlight OFF",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      const Text(
                        "Php. 24.99",
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context, true);
                    },
                    icon: const Icon(Icons.lock_open),
                    label: const Text(
                      "Unlock for Php. 24.99",
                      style: TextStyle(fontSize: 18),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent.shade400,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text(
                    "Maybe Later",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );

    if (result == true) {
      _sosActive = false; // stop the SOS loop if it was running

      await TorchLight.disableTorch();

      setState(() {
        _isFlashOn = false;
        _lightLit = false;
      });
    }
  }

  @override
  void dispose() {
    _sosActive = false;
    TorchLight.disableTorch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F10),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 180,
                height: 430,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(38),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xff555555),
                      Color(0xff353535),
                      Color(0xff1A1A1A),
                      Color(0xff0C0C0C),
                    ],
                    stops: [0.0, .25, .75, 1],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .55),
                      blurRadius: 40,
                      offset: const Offset(15, 25),
                    ),
                    const BoxShadow(
                      color: Colors.white10,
                      blurRadius: 3,
                      offset: Offset(-2, -2),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Left highlight
                    Positioned(
                      left: 12,
                      top: 18,
                      bottom: 18,
                      child: Container(
                        width: 3,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                    ),

                    // Right shadow
                    Positioned(
                      right: 8,
                      top: 20,
                      bottom: 20,
                      child: Container(
                        width: 2,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: .45),
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                    ),

                    // Flashlight Lens
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 28),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 80),
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                _lightLit
                                    ? Colors.yellow.shade200
                                    : Colors.grey.shade700,
                                Colors.grey.shade900,
                              ],
                            ),
                            boxShadow: [
                              if (_lightLit)
                                BoxShadow(
                                  color: Colors.yellow.withValues(alpha: .6),
                                  blurRadius: 35,
                                  spreadRadius: 6,
                                ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              _isSosMode
                                  ? Icons.sos_rounded
                                  : Icons.flashlight_on_rounded,
                              color: _lightLit ? Colors.black87 : Colors.white,
                              size: 42,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Power Button
                    Align(
                      alignment: const Alignment(0, .35),
                      child: GestureDetector(
                        onTap: _toggleFlashlight,
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 120),
                          scale: _isFlashOn ? .93 : 1,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: _isFlashOn
                                  ? const RadialGradient(
                                      colors: [
                                        Color(0xff7CFF9E),
                                        Color(0xff00C853),
                                        Color(0xff009624),
                                      ],
                                    )
                                  : const RadialGradient(
                                      colors: [
                                        Color(0xff666666),
                                        Color(0xff383838),
                                        Color(0xff191919),
                                      ],
                                    ),
                              border: Border.all(
                                color: Colors.white24,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .6),
                                  offset: const Offset(6, 8),
                                  blurRadius: 12,
                                ),
                                const BoxShadow(
                                  color: Colors.white10,
                                  offset: Offset(-2, -2),
                                  blurRadius: 3,
                                ),
                                if (_isFlashOn)
                                  BoxShadow(
                                    color: Colors.greenAccent.withValues(
                                      alpha: .5,
                                    ),
                                    blurRadius: 25,
                                  ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.power_settings_new_rounded,
                                color: Colors.white,
                                size: 42,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // LED
                    Align(
                      alignment: const Alignment(0, .75),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isFlashOn
                              ? Colors.greenAccent
                              : Colors.grey.shade700,
                          boxShadow: [
                            if (_isFlashOn)
                              BoxShadow(
                                color: Colors.greenAccent.withValues(alpha: .8),
                                blurRadius: 18,
                                spreadRadius: 2,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Steady / SOS mode slider toggle
              _ModeToggle(
                isSosMode: _isSosMode,
                enabled: !_isFlashOn,
                onChanged: (value) {
                  setState(() {
                    _isSosMode = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              // Slide across to open the App Info page
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _SlideToInfo(onSlideComplete: _openAppInfo),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAppInfo() {
    Navigator.of(context).push(_buildSlideRoute(const AppInfoPage()));
  }

  Route _buildSlideRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );
  }
}

/// A "slide to unlock"-style horizontal slider. Drag the thumb across the
/// track to open the App Info page; release early and it springs back.
class _SlideToInfo extends StatefulWidget {
  final VoidCallback onSlideComplete;

  const _SlideToInfo({required this.onSlideComplete});

  @override
  State<_SlideToInfo> createState() => _SlideToInfoState();
}

class _SlideToInfoState extends State<_SlideToInfo> {
  double _dragX = 0;
  bool _isDragging = false;
  bool _completing = false;

  static const double _height = 60;
  static const double _thumbSize = 52;
  static const double _padding = 4;

  void _onDragUpdate(DragUpdateDetails details, double maxDrag) {
    if (_completing) return;
    setState(() {
      _isDragging = true;
      _dragX = (_dragX + details.delta.dx).clamp(0.0, maxDrag);
    });
  }

  void _onDragEnd(double maxDrag) {
    if (_completing) return;

    final reachedThreshold = maxDrag > 0 && _dragX > maxDrag * 0.7;

    if (reachedThreshold) {
      setState(() {
        _isDragging = false;
        _completing = true;
        _dragX = maxDrag;
      });
      Future.delayed(const Duration(milliseconds: 180), () {
        widget.onSlideComplete();
        if (mounted) {
          setState(() {
            _dragX = 0;
            _completing = false;
          });
        }
      });
    } else {
      setState(() {
        _isDragging = false;
        _dragX = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDrag = constraints.maxWidth - _thumbSize - _padding * 2;
        final progress = maxDrag > 0 ? (_dragX / maxDrag).clamp(0.0, 1.0) : 0.0;

        return GestureDetector(
          onHorizontalDragUpdate: (d) => _onDragUpdate(d, maxDrag),
          onHorizontalDragEnd: (_) => _onDragEnd(maxDrag),
          child: Container(
            height: _height,
            padding: const EdgeInsets.all(_padding),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .05),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white10),
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: 1 - progress,
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Slide for App Info",
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white38,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: _isDragging
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  transform: Matrix4.translationValues(_dragX, 0, 0),
                  child: Container(
                    width: _thumbSize,
                    height: _thumbSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [
                          Color(0xff7CFF9E),
                          Color(0xff00C853),
                          Color(0xff009624),
                        ],
                      ),
                      border: Border.all(color: Colors.white24, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.greenAccent.withValues(alpha: .5),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.info_outline_rounded,
                      color: Colors.black87,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A sliding segmented control that switches between "Steady" and "SOS"
/// flashlight modes. Disabled (dimmed, non-interactive) while the torch
/// is currently on, since mode shouldn't change mid-session.
class _ModeToggle extends StatelessWidget {
  final bool isSosMode;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _ModeToggle({
    required this.isSosMode,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const double width = 220;
    const double height = 52;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1 : .4,
      child: GestureDetector(
        onHorizontalDragEnd: enabled
            ? (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity > 0) {
                  onChanged(true); // swiped right -> SOS
                } else if (velocity < 0) {
                  onChanged(false); // swiped left -> Steady
                }
              }
            : null,
        onTapUp: enabled
            ? (details) {
                final tappedRight = details.localPosition.dx > width / 2;
                onChanged(tappedRight);
              }
            : null,
        child: Container(
          width: width,
          height: height,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .05),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white10),
          ),
          child: Stack(
            children: [
              AnimatedAlign(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                alignment: isSosMode
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  width: width / 2 - 4,
                  height: height - 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: isSosMode
                        ? const LinearGradient(
                            colors: [Color(0xffFF6B6B), Color(0xffE53935)],
                          )
                        : const LinearGradient(
                            colors: [Color(0xff7CFF9E), Color(0xff00C853)],
                          ),
                    boxShadow: [
                      BoxShadow(
                        color: (isSosMode ? Colors.red : Colors.greenAccent)
                            .withOpacity(.4),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        "Steady",
                        style: TextStyle(
                          color: !isSosMode ? Colors.black : Colors.white70,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        "SOS",
                        style: TextStyle(
                          color: isSosMode ? Colors.black : Colors.white70,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// App information / about screen, styled to match the flashlight page:
/// same dark background, the same card treatment used by the payment
/// sheet, and the same green accent used throughout the app.
class AppInfoPage extends StatelessWidget {
  const AppInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F10),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "App Info",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [
                      Color(0xff7CFF9E),
                      Color(0xff00C853),
                      Color(0xff009624),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.greenAccent.withValues(alpha: .4),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.flashlight_on_rounded,
                  color: Colors.black87,
                  size: 42,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                "Flashlight Pro",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                "Version 1.0.0",
                style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
              ),
            ),
            const SizedBox(height: 28),
            _InfoCard(
              child: Text(
                "A simple, focused flashlight app with a Steady mode for "
                "everyday use and an SOS mode that blinks the Morse code "
                "distress signal for emergencies.",
                style: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 20),
            _InfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _FeatureRow(
                    icon: Icons.flashlight_on_rounded,
                    label: "Steady beam",
                    description: "One tap for a constant, reliable light.",
                  ),
                  _FeatureDivider(),
                  _FeatureRow(
                    icon: Icons.sos_rounded,
                    label: "SOS Morse mode",
                    description: "Blinks S-O-S automatically for emergencies.",
                  ),
                  _FeatureDivider(),
                  _FeatureRow(
                    icon: Icons.swipe_rounded,
                    label: "Slide controls",
                    description: "Swipe to switch modes or open this page.",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Center(
              child: Text(
                "Build By Christian Barbosa, 2026",
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;

  const _InfoCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white10),
      ),
      child: child,
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;

  const _FeatureRow({
    required this.icon,
    required this.label,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.greenAccent.withValues(alpha: .12),
          ),
          child: Icon(icon, color: Colors.greenAccent, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeatureDivider extends StatelessWidget {
  const _FeatureDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Divider(color: Colors.white.withValues(alpha: .08), height: 1),
    );
  }
}
