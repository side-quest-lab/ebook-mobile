import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:just_audio/just_audio.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

/// Audio book player screen with full playback controls.
///
/// Features:
/// - Play/pause, skip forward/backward 30s
/// - Chapter list for navigation
/// - Progress slider with time display
/// - Book cover and metadata
/// - Playback speed controls (0.5x - 2x)
/// - Background playback support
/// - Sleep timer functionality
class ListenBookScreen extends StatefulWidget {
  final Book book;
  final List<Chapter> chapters;

  const ListenBookScreen({
    super.key,
    required this.book,
    this.chapters = MockData.atomicHabitsChapters,
  });

  @override
  State<ListenBookScreen> createState() => _ListenBookScreenState();
}

class _ListenBookScreenState extends State<ListenBookScreen> {
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  double _playbackSpeed = 1.0;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  int _currentChapterIndex = 0;
  Timer? _sleepTimer;
  int? _sleepTimerMinutes;

  // Stream subscriptions
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
    _loadInitialChapter();
  }

  void _initializePlayer() {
    _audioPlayer = AudioPlayer();

    // Listen to player state changes
    _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
        });
      }
    });

    // Listen to position changes
    _positionSubscription = _audioPlayer.positionStream.listen((position) {
      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
      }
    });

    // Listen to duration changes
    _durationSubscription = _audioPlayer.durationStream.listen((duration) {
      if (mounted && duration != null) {
        setState(() {
          _totalDuration = duration;
        });
      }
    });

    // Set initial playback speed
    _audioPlayer.setSpeed(_playbackSpeed);
  }

  Future<void> _loadInitialChapter() async {
    await _loadChapterAudio(0);
  }

  Future<void> _loadChapterAudio(int index) async {
    if (index < 0 || index >= widget.chapters.length) return;

    final chapter = widget.chapters[index];
    final audioUrl = chapter.audioUrl;

    if (audioUrl != null && audioUrl.isNotEmpty) {
      try {
        if (audioUrl.startsWith('assets/')) {
          // Load from assets
          await _audioPlayer.setAsset(audioUrl);
        } else if (audioUrl.startsWith('http')) {
          // Load from URL
          await _audioPlayer.setUrl(audioUrl);
        }
        debugPrint('Loaded audio: $audioUrl');
      } catch (e) {
        debugPrint('Error loading audio: $e');
      }
    }
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _sleepTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    HapticFeedback.mediumImpact();
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  Future<void> _skipForward() async {
    HapticFeedback.lightImpact();
    final newPosition = _currentPosition + const Duration(seconds: 30);
    await _audioPlayer.seek(newPosition);
  }

  Future<void> _skipBackward() async {
    HapticFeedback.lightImpact();
    final newPosition = _currentPosition - const Duration(seconds: 30);
    await _audioPlayer.seek(
      newPosition < Duration.zero ? Duration.zero : newPosition,
    );
  }

  Future<void> _seekTo(Duration position) async {
    await _audioPlayer.seek(position);
  }

  Future<void> _setPlaybackSpeed(double speed) async {
    HapticFeedback.lightImpact();
    setState(() {
      _playbackSpeed = speed;
    });
    await _audioPlayer.setSpeed(speed);
  }

  Future<void> _playChapter(int index) async {
    HapticFeedback.mediumImpact();
    setState(() {
      _currentChapterIndex = index;
    });

    // Load and play the chapter audio
    await _loadChapterAudio(index);
    await _audioPlayer.seek(Duration.zero);
    await _audioPlayer.play();
  }

  void _showSleepTimerBottomSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _SleepTimerBottomSheet(
        currentMinutes: _sleepTimerMinutes,
        onTimerSelected: (minutes) {
          setState(() {
            _sleepTimerMinutes = minutes;
          });
          _setSleepTimer(minutes);
          context.pop();
        },
        onCancel: () {
          _cancelSleepTimer();
          context.pop();
        },
      ),
    );
  }

  void _setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    if (minutes != null && minutes > 0) {
      _sleepTimer = Timer(Duration(minutes: minutes), () {
        _audioPlayer.pause();
        if (mounted) {
          setState(() {
            _sleepTimerMinutes = null;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Sleep timer finished')));
        }
      });
    }
  }

  void _cancelSleepTimer() {
    _sleepTimer?.cancel();
    setState(() {
      _sleepTimerMinutes = null;
    });
  }

  void _showChapterList() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _ChapterListBottomSheet(
        chapters: widget.chapters,
        currentChapterIndex: _currentChapterIndex,
        currentPosition: _currentPosition,
        onChapterSelected: _playChapter,
      ),
    );
  }

  void _showSpeedSelector() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _SpeedSelectorBottomSheet(
        currentSpeed: _playbackSpeed,
        onSpeedSelected: _setPlaybackSpeed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return TransparentStatusBarScaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryDark, AppColors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── App bar ────────────────────────────────────────────────
              _buildAppBar(theme),

              // ── Main content ───────────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.only(bottom: bottomPadding + 24),
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.lg),
                      // ── Book cover ───────────────────────────────────────
                      _buildBookCover(),
                      const SizedBox(height: AppSpacing.xl),

                      // ── Book info ────────────────────────────────────────
                      _buildBookInfo(theme),
                      const SizedBox(height: AppSpacing.xl),

                      // ── Progress slider ─────────────────────────────────
                      _buildProgressSlider(theme),
                      const SizedBox(height: AppSpacing.md),

                      // ── Time display ────────────────────────────────────
                      _buildTimeDisplay(),
                      const SizedBox(height: AppSpacing.xl),

                      // ── Main playback controls ─────────────────────────
                      _buildPlaybackControls(),
                      const SizedBox(height: AppSpacing.xl),

                      // ── Secondary controls ──────────────────────────────
                      _buildSecondaryControls(),
                      const SizedBox(height: AppSpacing.xl),

                      // ── Current chapter indicator ───────────────────────
                      _buildCurrentChapterIndicator(theme),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: Icon(
              PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold),
              color: AppColors.white,
              size: 28,
            ),
          ),
          Text(
            'Now Playing',
            style: AppTypography.titleMedium.copyWith(color: AppColors.white),
          ),
          IconButton(
            onPressed: () {
              // Show more options
            },
            icon: Icon(
              PhosphorIcons.dotsThreeVertical(PhosphorIconsStyle.bold),
              color: AppColors.white,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookCover() {
    return Hero(
      tag: 'book_cover_audioplayer_${widget.book.id}',
      child: Container(
        width: 200,
        height: 280,
        decoration: const BoxDecoration(
          borderRadius: AppRadius.borderLG,
          boxShadow: AppShadows.xl,
          color: AppColors.white,
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          widget.book.coverUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return ColoredBox(
              color: const Color(0xFFE0E0E0),
              child: Icon(
                PhosphorIcons.bookOpen(PhosphorIconsStyle.bold),
                size: 64,
                color: const Color(0xFF9E9E9E),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBookInfo(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      child: Column(
        children: [
          Text(
            widget.book.title,
            style: AppTypography.headlineSmall.copyWith(color: AppColors.black),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'by ${widget.book.author}',
            style: AppTypography.bodyLarge.copyWith(
              color: const Color(0xFF757575),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          if (widget.book.narrator != null)
            Text(
              'Narrated by ${widget.book.narrator}',
              style: AppTypography.bodyMedium.copyWith(
                color: const Color(0xFF9E9E9E),
              ),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }

  Widget _buildProgressSlider(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: SliderTheme(
        data: SliderThemeData(
          activeTrackColor: AppColors.primary,
          inactiveTrackColor: const Color(0xFFE0E0E0),
          thumbColor: AppColors.primary,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          overlayColor: AppColors.primary.withValues(alpha: 0.2),
          trackHeight: 4,
        ),
        child: Slider(
          value: _currentPosition.inSeconds.toDouble(),
          min: 0,
          max: _totalDuration.inSeconds > 0
              ? _totalDuration.inSeconds.toDouble()
              : 1,
          onChanged: (value) {
            _seekTo(Duration(seconds: value.toInt()));
          },
        ),
      ),
    );
  }

  Widget _buildTimeDisplay() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _formatDuration(_currentPosition),
            style: AppTypography.labelMedium.copyWith(
              color: const Color(0xFF757575),
            ),
          ),
          Text(
            _formatDuration(_totalDuration),
            style: AppTypography.labelMedium.copyWith(
              color: const Color(0xFF757575),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Skip backward
        _ControlButton(
          icon: PhosphorIcons.skipBack(PhosphorIconsStyle.bold),
          label: '-30s',
          onTap: _skipBackward,
        ),
        const SizedBox(width: AppSpacing.xl),

        // Play/Pause
        _PlayPauseButton(isPlaying: _isPlaying, onTap: _togglePlayPause),
        const SizedBox(width: AppSpacing.xl),

        // Skip forward
        _ControlButton(
          icon: PhosphorIcons.skipForward(PhosphorIconsStyle.bold),
          label: '+30s',
          onTap: _skipForward,
        ),
      ],
    );
  }

  Widget _buildSecondaryControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _SecondaryControlButton(
            icon: PhosphorIcons.list(PhosphorIconsStyle.bold),
            label: 'Chapters',
            onTap: _showChapterList,
          ),
          _SecondaryControlButton(
            icon: PhosphorIcons.gauge(PhosphorIconsStyle.bold),
            label: '${_playbackSpeed}x',
            onTap: _showSpeedSelector,
          ),
          _SecondaryControlButton(
            icon: _sleepTimerMinutes != null
                ? PhosphorIcons.moon(PhosphorIconsStyle.fill)
                : PhosphorIcons.moon(PhosphorIconsStyle.bold),
            label: _sleepTimerMinutes != null
                ? '${_sleepTimerMinutes}m'
                : 'Sleep',
            onTap: _showSleepTimerBottomSheet,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentChapterIndicator(ThemeData theme) {
    final currentChapter = widget
        .chapters[_currentChapterIndex.clamp(0, widget.chapters.length - 1)];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.borderMD,
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: AppRadius.borderMD,
            ),
            child: Center(
              child: Text(
                '${currentChapter.number}',
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Chapter',
                  style: AppTypography.labelSmall.copyWith(
                    color: const Color(0xFF9E9E9E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  currentChapter.title,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(
            PhosphorIcons.caretRight(PhosphorIconsStyle.bold),
            color: const Color(0xFFBDBDBD),
            size: 20,
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: AppShadows.md,
            ),
            child: Icon(icon, color: AppColors.black, size: 24),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: const Color(0xFF757575),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onTap;

  const _PlayPauseButton({required this.isPlaying, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 80,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
          boxShadow: AppShadows.primaryShadow,
        ),
        child: Icon(
          isPlaying
              ? PhosphorIcons.pause(PhosphorIconsStyle.fill)
              : PhosphorIcons.play(PhosphorIconsStyle.fill),
          color: AppColors.white,
          size: 36,
        ),
      ),
    );
  }
}

class _SecondaryControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SecondaryControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: AppShadows.sm,
            ),
            child: Icon(icon, color: AppColors.black, size: 20),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: const Color(0xFF757575),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedSelectorBottomSheet extends StatelessWidget {
  final double currentSpeed;
  final ValueChanged<double> onSpeedSelected;

  static const List<double> speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  const _SpeedSelectorBottomSheet({
    required this.currentSpeed,
    required this.onSpeedSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadius.md),
          topRight: Radius.circular(AppRadius.md),
        ),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            decoration: const BoxDecoration(
              color: Color(0xFFE0E0E0),
              borderRadius: AppRadius.borderFull,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Playback Speed',
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: speeds.map((speed) {
                    final isSelected = speed == currentSpeed;
                    return GestureDetector(
                      onTap: () => onSpeedSelected(speed),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : const Color(0xFFF5F5F5),
                          borderRadius: AppRadius.borderMD,
                        ),
                        child: Text(
                          '${speed}x',
                          style: AppTypography.labelMedium.copyWith(
                            color: isSelected
                                ? AppColors.white
                                : AppColors.black,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SleepTimerBottomSheet extends StatelessWidget {
  final int? currentMinutes;
  final ValueChanged<int?> onTimerSelected;
  final VoidCallback onCancel;

  const _SleepTimerBottomSheet({
    required this.currentMinutes,
    required this.onTimerSelected,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadius.md),
          topRight: Radius.circular(AppRadius.md),
        ),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            decoration: const BoxDecoration(
              color: Color(0xFFE0E0E0),
              borderRadius: AppRadius.borderFull,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sleep Timer',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.black,
                      ),
                    ),
                    if (currentMinutes != null)
                      TextButton(
                        onPressed: onCancel,
                        child: Text(
                          'Cancel',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _SleepTimerOption(
                      label: '15 min',
                      value: 15,
                      isSelected: currentMinutes == 15,
                      onTap: () => onTimerSelected(15),
                    ),
                    _SleepTimerOption(
                      label: '30 min',
                      value: 30,
                      isSelected: currentMinutes == 30,
                      onTap: () => onTimerSelected(30),
                    ),
                    _SleepTimerOption(
                      label: '45 min',
                      value: 45,
                      isSelected: currentMinutes == 45,
                      onTap: () => onTimerSelected(45),
                    ),
                    _SleepTimerOption(
                      label: '1 hour',
                      value: 60,
                      isSelected: currentMinutes == 60,
                      onTap: () => onTimerSelected(60),
                    ),
                    _SleepTimerOption(
                      label: '1.5 hours',
                      value: 90,
                      isSelected: currentMinutes == 90,
                      onTap: () => onTimerSelected(90),
                    ),
                    _SleepTimerOption(
                      label: 'End of chapter',
                      value: null,
                      isSelected: currentMinutes == null,
                      onTap: () => onTimerSelected(null),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SleepTimerOption extends StatelessWidget {
  final String label;
  final int? value;
  final bool isSelected;
  final VoidCallback onTap;

  const _SleepTimerOption({
    required this.label,
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : const Color(0xFFF5F5F5),
          borderRadius: AppRadius.borderMD,
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: isSelected ? AppColors.white : AppColors.black,
          ),
        ),
      ),
    );
  }
}

class _ChapterListBottomSheet extends StatefulWidget {
  final List<Chapter> chapters;
  final int currentChapterIndex;
  final Duration currentPosition;
  final ValueChanged<int> onChapterSelected;

  const _ChapterListBottomSheet({
    required this.chapters,
    required this.currentChapterIndex,
    required this.currentPosition,
    required this.onChapterSelected,
  });

  @override
  State<_ChapterListBottomSheet> createState() =>
      _ChapterListBottomSheetState();
}

class _ChapterListBottomSheetState extends State<_ChapterListBottomSheet> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    // Scroll to current chapter after layout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentChapter();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToCurrentChapter() {
    final index = widget.currentChapterIndex;
    if (index > 0 && index < widget.chapters.length) {
      final position = index * 80.0; // Approximate item height
      _scrollController.animateTo(
        position,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadius.md),
          topRight: Radius.circular(AppRadius.md),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            decoration: const BoxDecoration(
              color: Color(0xFFE0E0E0),
              borderRadius: AppRadius.borderFull,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Chapters',
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.black,
                  ),
                ),
                Text(
                  '${widget.chapters.length} chapters',
                  style: AppTypography.bodyMedium.copyWith(
                    color: const Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              itemCount: widget.chapters.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final chapter = widget.chapters[index];
                final isCurrent = index == widget.currentChapterIndex;
                final isPast = index < widget.currentChapterIndex;

                return GestureDetector(
                  onTap: () => widget.onChapterSelected(index),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : const Color(0xFFF5F5F5),
                      borderRadius: AppRadius.borderMD,
                      border: isCurrent
                          ? Border.all(color: AppColors.primary, width: 2)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? AppColors.primary
                                : const Color(0xFFE0E0E0),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: isPast
                                ? Icon(
                                    PhosphorIcons.check(
                                      PhosphorIconsStyle.bold,
                                    ),
                                    color: isCurrent
                                        ? AppColors.white
                                        : const Color(0xFF757575),
                                    size: 20,
                                  )
                                : Text(
                                    '${chapter.number}',
                                    style: AppTypography.labelMedium.copyWith(
                                      color: isCurrent
                                          ? AppColors.white
                                          : const Color(0xFF616161),
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                chapter.title,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.black,
                                  fontWeight: isCurrent
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatChapterDuration(chapter.duration),
                                style: AppTypography.labelSmall.copyWith(
                                  color: const Color(0xFF9E9E9E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isCurrent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: AppRadius.borderSM,
                            ),
                            child: Text(
                              'Playing',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  String _formatChapterDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
