import 'dart:math' as math;

import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:material_ui/material_ui.dart';

/// Public seat item shown on the game table (`P23`-`P26`).
///
/// Active players never carry a role label.
@immutable
class TableSeat {
  const new({
    required this.playerId,
    required this.name,
    required this.seat,
    required this.isActive,
    this.revealedRole,
  });

  final String playerId;
  final String name;
  final int seat;
  final bool isActive;
  final Role? revealedRole;
}

/// Active game table screen (`P23` timer running/idle, `P24` time up, `P25`
/// timer off) with a circular player orbit framing the per-turn clue timer.
///
/// Eliminated players stay muted at their seat on the orbit. The amber line
/// highlight marks the current clue speaker. The next icon moves clockwise
/// to the next active player and starts a fresh countdown when enabled.
class TableScreen extends StatefulWidget {
  const new({
    required this.seats,
    required this.firstSpeakerName,
    required this.timerDuration,
    required this.remainingMs,
    required this.isTimerRunning,
    required this.onToggleTimer,
    required this.onResetTimer,
    required this.onSelectOut,
    required this.onCancelRound,
    required this.onBackToHome,
    this.currentSpeakerId,
    this.onNextSpeaker,
    this.soundEnabled = true,
    this.onToggleSound,
    this.onFinalCountdownTick,
    this.onTimeUp,
    super.key,
  });

  final List<TableSeat> seats;
  final String firstSpeakerName;
  final String? currentSpeakerId;
  final TimerDuration timerDuration;
  final int remainingMs;
  final bool isTimerRunning;
  final VoidCallback onToggleTimer;
  final VoidCallback onResetTimer;
  final VoidCallback? onNextSpeaker;
  final VoidCallback onSelectOut;
  final VoidCallback onCancelRound;
  final VoidCallback onBackToHome;
  final bool soundEnabled;
  final VoidCallback? onToggleSound;
  final VoidCallback? onFinalCountdownTick;
  final VoidCallback? onTimeUp;

  @override
  State<TableScreen> createState() => _TableScreenState();
}

class _TableScreenState extends State<TableScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  int? _lastTickSecond;
  bool _notifiedTimeUp = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant TableScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
    _checkTimerAudioCues(oldWidget);
  }

  void _syncPulse() {
    final animate =
        widget.isTimerRunning &&
        widget.timerDuration != TimerDuration.off &&
        HayoooMotion.resolve(context, const Duration(milliseconds: 1400)) !=
            Duration.zero;
    if (animate && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!animate && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  void _checkTimerAudioCues(TableScreen oldWidget) {
    if (widget.timerDuration == TimerDuration.off) return;
    final totalMs = widget.timerDuration.seconds * 1000;
    if (widget.currentSpeakerId != oldWidget.currentSpeakerId ||
        widget.firstSpeakerName != oldWidget.firstSpeakerName ||
        widget.remainingMs >= totalMs) {
      _lastTickSecond = null;
      _notifiedTimeUp = false;
      return;
    }
    if (widget.remainingMs <= 0 &&
        oldWidget.remainingMs > 0 &&
        !_notifiedTimeUp) {
      _notifiedTimeUp = true;
      widget.onTimeUp?.call();
      return;
    }
    if (widget.isTimerRunning && widget.remainingMs > 0) {
      final sec = (widget.remainingMs / 1000).ceil();
      if (sec <= 5 && sec != _lastTickSecond) {
        _lastTickSecond = sec;
        widget.onFinalCountdownTick?.call();
      }
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  String _formatClock(int ms) {
    final clamped = ms < 0 ? 0 : ms;
    final seconds = (clamped / 1000).ceil();
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    final mm = mins.toString().padLeft(2, '0');
    final ss = secs.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final timerEnabled = widget.timerDuration != TimerDuration.off;
    final totalMs = widget.timerDuration.seconds * 1000;
    final isTimeUp =
        timerEnabled && widget.remainingMs <= 0 && !widget.isTimerRunning;
    final isFinalSeconds =
        timerEnabled &&
        widget.remainingMs > 0 &&
        widget.remainingMs <= 5000 &&
        widget.isTimerRunning;
    final orderedSeats = List<TableSeat>.of(widget.seats)
      ..sort((a, b) => a.seat.compareTo(b.seat));
    final activeCount = orderedSeats.where((seat) => seat.isActive).length;
    final isInitialTime = widget.remainingMs >= totalMs;
    final progress = timerEnabled && totalMs > 0
        ? (widget.remainingMs / totalMs).clamp(0.0, 1.0)
        : 0.0;

    final toggleLabel = widget.isTimerRunning
        ? AppStrings.tableTimerPause
        : (isInitialTime
              ? AppStrings.tableTimerStart
              : AppStrings.tableTimerResume);

    final ringColor = isTimeUp
        ? colors.onWarningContainer
        : (isFinalSeconds ? colors.amber : colors.rose);

    final controls = <Widget>[
      if (timerEnabled && !isTimeUp)
        _TimerIconButton(
          tooltip: toggleLabel,
          iconAsset: widget.isTimerRunning
              ? AppAssets.icPause
              : AppAssets.icPlay,
          onPressed: widget.onToggleTimer,
        ),
      if (widget.onNextSpeaker case final onNext? when activeCount > 1)
        _TimerIconButton(
          tooltip: AppStrings.tableNextSpeakerCta,
          iconAsset: AppAssets.icChevronRight,
          onPressed: onNext,
          emphasized: true,
        ),
      if (timerEnabled && (!isInitialTime || widget.isTimerRunning))
        _TimerIconButton(
          tooltip: isTimeUp
              ? AppStrings.tableTimerPrepare
              : AppStrings.tableTimerReset,
          iconAsset: AppAssets.icReset,
          onPressed: widget.onResetTimer,
        ),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          widget.onBackToHome();
        }
      },
      child: HayoooScaffold(
        topBar: HayoooTopBar(
          title: AppStrings.tableTitle,
          onBack: widget.onBackToHome,
          trailing: PopupMenuButton<_TableMenuAction>(
            tooltip: AppStrings.roundOptions,
            icon: HayoooSvg(
              AppAssets.icMoreVert,
              size: 24,
              color: colors.onSurface,
            ),
            onSelected: (action) {
              switch (action) {
                case _TableMenuAction.toggleSound:
                  widget.onToggleSound?.call();
                case _TableMenuAction.cancelRound:
                  widget.onCancelRound();
              }
            },
            itemBuilder: (_) => [
              if (widget.onToggleSound != null)
                PopupMenuItem(
                  value: _TableMenuAction.toggleSound,
                  child: Row(
                    children: [
                      HayoooSvg(
                        widget.soundEnabled
                            ? AppAssets.icVolumeOff
                            : AppAssets.icVolumeOn,
                        size: 18,
                        color: colors.onSurface,
                      ),
                      const SizedBox(width: HayoooSpacing.xs),
                      Flexible(
                        child: Text(
                          widget.soundEnabled
                              ? AppStrings.soundMute
                              : AppStrings.soundUnmute,
                        ),
                      ),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: _TableMenuAction.cancelRound,
                child: HayoooPopupDestructiveText(
                  AppStrings.tableCancelRoundAction,
                ),
              ),
            ],
          ),
        ),
        bottomBar: HayoooPrimaryButton(
          label: AppStrings.tableSelectOutCta,
          iconAsset: AppAssets.icPlayerOut,
          onPressed: widget.onSelectOut,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: HayoooSpacing.sm),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(
                  0,
                  constraints.maxHeight - HayoooSpacing.sm,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppStrings.tableActiveCount(activeCount),
                    textAlign: TextAlign.center,
                    style: text.label.copyWith(color: colors.onSurfaceMuted),
                  ),
                  const SizedBox(height: HayoooSpacing.xs),
                  _TableOrbitArena(
                    seats: orderedSeats,
                    currentSpeakerId: widget.currentSpeakerId,
                    currentSpeakerName: widget.firstSpeakerName,
                    timerEnabled: timerEnabled,
                    clockText: _formatClock(widget.remainingMs),
                    progress: progress,
                    isTimeUp: isTimeUp,
                    ringColor: ringColor,
                    pulse: _pulse,
                    controls: controls.isEmpty
                        ? null
                        : Padding(
                            padding: const EdgeInsets.only(
                              top: HayoooSpacing.sm,
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: HayoooSpacing.sm,
                              runSpacing: HayoooSpacing.xs,
                              children: controls,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _TableMenuAction { toggleSound, cancelRound }

class _TimerIconButton extends StatelessWidget {
  const new({
    required this.tooltip,
    required this.iconAsset,
    required this.onPressed,
    this.emphasized = false,
  });

  final String tooltip;
  final String iconAsset;
  final VoidCallback onPressed;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(HayoooSpacing.minTouchTarget),
        backgroundColor: emphasized ? colors.surfaceRaised : colors.surface,
        side: BorderSide(color: emphasized ? colors.rose : colors.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HayoooRadius.control),
        ),
      ),
      icon: HayoooSvg(iconAsset, size: 22, color: colors.onSurface),
    );
  }
}

class _TableOrbitArena extends StatelessWidget {
  const new({
    required this.seats,
    required this.currentSpeakerId,
    required this.currentSpeakerName,
    required this.timerEnabled,
    required this.clockText,
    required this.progress,
    required this.isTimeUp,
    required this.ringColor,
    required this.pulse,
    required this.controls,
  });

  final List<TableSeat> seats;
  final String? currentSpeakerId;
  final String currentSpeakerName;
  final bool timerEnabled;
  final String clockText;
  final double progress;
  final bool isTimeUp;
  final Color ringColor;
  final Animation<double> pulse;
  final Widget? controls;

  List<Rect>? _seatPositions(Size size, double screenWidth, double textScale) {
    if (seats.isEmpty ||
        seats.length > 10 ||
        textScale >= 1.5 ||
        (textScale >= HayoooSpacing.compactTextScale && seats.length >= 9) ||
        screenWidth < 320) {
      return null;
    }

    final widthFactor = switch (seats.length) {
      <= 6 => 0.30,
      <= 8 => 0.23,
      _ => 0.21,
    };
    final seatWidth = size.width * widthFactor;
    final seatHeight = 36 + 10 * textScale;
    final radiusX = (size.width - seatWidth) / 2 - HayoooSpacing.xxs;
    final radiusY = (size.height - seatHeight) / 2 - HayoooSpacing.xs;
    if (radiusX <= 0 || radiusY <= 0 || seatWidth < 52) return null;

    final center = size.center(Offset.zero);
    final positions = <Rect>[];
    for (var index = 0; index < seats.length; index++) {
      final angle = -math.pi / 2 + 2 * math.pi * index / seats.length;
      final rect = Rect.fromCenter(
        center:
            center +
            Offset(math.cos(angle) * radiusX, math.sin(angle) * radiusY),
        width: seatWidth,
        height: seatHeight,
      );
      if (positions.any(rect.inflate(2).overlaps)) return null;
      positions.add(rect);
    }
    return positions;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min<double>(constraints.maxWidth, 396);
        final size = Size(width, width * 1.04);
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final positions = _seatPositions(size, screenWidth, scale);

        Widget timer(double diameter) => _CenterOrbitTimer(
          diameter: diameter,
          timerEnabled: timerEnabled,
          clockText: clockText,
          progress: progress,
          isTimeUp: isTimeUp,
          ringColor: ringColor,
          pulse: pulse,
        );

        Widget nameplate(TableSeat seat, {required bool onOrbit}) =>
            _OrbitSeatBadge(
              seat: seat,
              isCurrentSpeaker:
                  seat.isActive &&
                  (currentSpeakerId != null
                      ? seat.playerId == currentSpeakerId
                      : seat.name == currentSpeakerName),
              onOrbit: onOrbit,
              dense: onOrbit && seats.length >= 9,
            );

        if (positions == null) {
          return Column(
            children: [
              SizedBox.square(
                dimension: math.min(width, 186),
                child: Stack(
                  alignment: Alignment.center,
                  fit: StackFit.expand,
                  children: [
                    const _TableSurface(),
                    Center(child: timer(math.min(width * 0.74, 146))),
                  ],
                ),
              ),
              ?controls,
              const SizedBox(height: HayoooSpacing.md),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: HayoooSpacing.xs,
                runSpacing: HayoooSpacing.xs,
                children: [
                  for (final seat in seats) nameplate(seat, onOrbit: false),
                ],
              ),
            ],
          );
        }

        final diameter = math.min<double>(width * 0.42, 162);
        return Column(
          children: [
            SizedBox.fromSize(
              size: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.square(
                    dimension: width * 0.98,
                    child: const _TableSurface(),
                  ),
                  timer(diameter),
                  for (var index = 0; index < seats.length; index++)
                    Positioned.fromRect(
                      key: ValueKey(seats[index].playerId),
                      rect: positions[index],
                      child: nameplate(seats[index], onOrbit: true),
                    ),
                ],
              ),
            ),
            ?controls,
          ],
        );
      },
    );
  }
}

/// The felt and printed rail are part of the table, behind the timer and seats.
class _TableSurface extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.15, -0.2),
            radius: 0.66,
            colors: [
              Color.alphaBlend(
                colors.cardCover.withValues(alpha: 0.50),
                colors.surfaceRaised,
              ),
              colors.surfaceRaised,
              colors.surface,
            ],
            stops: const [0.1, 0.76, 1],
          ),
        ),
        child: const HayoooSvg(AppAssets.ornamentTableOrbit),
      ),
    );
  }
}

class _CenterOrbitTimer extends StatelessWidget {
  const new({
    required this.diameter,
    required this.timerEnabled,
    required this.clockText,
    required this.progress,
    required this.isTimeUp,
    required this.ringColor,
    required this.pulse,
  });

  final double diameter;
  final bool timerEnabled;
  final String clockText;
  final double progress;
  final bool isTimeUp;
  final Color ringColor;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return SizedBox.square(
      dimension: diameter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: colors.rose.withValues(alpha: 0.40)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (timerEnabled)
              RepaintBoundary(
                child: CustomPaint(
                  size: Size.square(diameter),
                  painter: _OrbitProgressPainter(
                    progress: progress,
                    color: ringColor,
                    trackColor: colors.divider,
                    strokeWidth: 2.5,
                    pulse: pulse,
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(diameter * 0.15),
              child: timerEnabled
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            clockText,
                            style: text.timer.copyWith(
                              color: isTimeUp ? ringColor : colors.onSurface,
                            ),
                          ),
                          if (isTimeUp)
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                AppStrings.tableTimeUpTitle,
                                style: text.caption.copyWith(color: ringColor),
                              ),
                            ),
                        ],
                      ),
                    )
                  : HayoooSvg(
                      AppAssets.brandMark,
                      size: diameter * 0.51,
                      colorFilter: ColorFilter.mode(
                        Colors.white.withValues(alpha: 0.86),
                        BlendMode.modulate,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrbitProgressPainter extends CustomPainter {
  new({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
    required this.pulse,
  }) : super(repaint: pulse);

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;
  final Animation<double> pulse;

  final Paint _trackPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _activePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.43;
    final rect = Rect.fromCircle(center: center, radius: radius);

    _trackPaint
      ..color = trackColor
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 0, math.pi * 2, false, _trackPaint);

    if (progress <= 0) return;
    final pulseValue = pulse.value;
    _activePaint
      ..color = color.withValues(alpha: 0.85 + pulseValue * 0.15)
      ..strokeWidth = strokeWidth + pulseValue * 1.2;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      _activePaint,
    );
  }

  @override
  bool shouldRepaint(_OrbitProgressPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.pulse != pulse;
}

class _OrbitSeatBadge extends StatelessWidget {
  const new({
    required this.seat,
    required this.isCurrentSpeaker,
    required this.onOrbit,
    required this.dense,
  });

  final TableSeat seat;
  final bool isCurrentSpeaker;
  final bool onOrbit;
  final bool dense;

  String? _roleLabel(Role? role) => switch (role) {
    Role.mortal => AppStrings.roleMortal,
    Role.vampire => AppStrings.roleVampire,
    Role.phantom => AppStrings.rolePhantom,
    Role.jester => AppStrings.roleJester,
    Role.reaper => AppStrings.roleReaper,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final isOut = !seat.isActive;
    final role = isOut ? seat.revealedRole : null;
    final roleName = _roleLabel(role);
    final semanticLabel = isOut
        ? AppStrings.tableSeatOutSemantics(seat.name, roleName)
        : (isCurrentSpeaker
              ? AppStrings.tableSeatCurrentSemantics(seat.name)
              : seat.name);
    final borderColor = isCurrentSpeaker
        ? colors.amber
        : (isOut ? colors.divider : colors.outline.withValues(alpha: 0.7));

    return Semantics(
      selected: isCurrentSpeaker ? true : null,
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isOut ? colors.surface : colors.surfaceRaised,
          borderRadius: BorderRadius.circular(HayoooRadius.compact),
          border: Border.all(
            color: borderColor,
            width: isCurrentSpeaker ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: onOrbit ? HayoooSpacing.xxs : HayoooSpacing.sm,
            vertical: HayoooSpacing.xxs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (role != null) ...[
                HayoooSvg(
                  AppAssets.roleIcon(role.name),
                  size: 12,
                  color: colors.onSurfaceMuted,
                ),
                const SizedBox(width: HayoooSpacing.xxs),
              ],
              Flexible(
                child: Text(
                  seat.name,
                  maxLines: onOrbit ? 2 : null,
                  overflow: onOrbit ? TextOverflow.ellipsis : null,
                  textAlign: TextAlign.center,
                  style: (dense ? text.caption : text.label).copyWith(
                    color: isOut ? colors.onSurfaceMuted : colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
