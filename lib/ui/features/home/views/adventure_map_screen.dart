import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/curriculum_models.dart';
import '../../../core/animated_world_backdrop.dart';
import '../../../core/app_themes.dart';
import '../../../core/confetti_overlay.dart';
import '../../../core/toy_button_3d.dart';
import '../../settings/views/settings_screen.dart';
import '../../studio/views/method_studio_screen.dart';
import '../view_models/home_view_model.dart';
import 'hero_cube_3d.dart';

class AdventureMapScreen extends StatefulWidget {
  const AdventureMapScreen({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  State<AdventureMapScreen> createState() => _AdventureMapScreenState();
}

class _AdventureMapScreenState extends State<AdventureMapScreen> {
  final TextEditingController _searchController = TextEditingController();
  final math.Random _rng = math.Random();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openMethod(MethodMeta meta) async {
    await widget.viewModel.audioService.playStepJingle();
    await widget.viewModel.markLastMethod(meta.id);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MethodStudioScreen(
          methodMeta: meta,
          homeViewModel: widget.viewModel,
        ),
      ),
    );
  }

  void _openSettings() {
    widget.viewModel.audioService.playClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(homeViewModel: widget.viewModel),
      ),
    );
  }

  void _showThemePickerSheet() {
    widget.viewModel.audioService.playPop();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final currentId = widget.viewModel.progress.bgTheme;
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '🎨 Pick Your Background World!',
                style: GoogleFonts.fredoka(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 14),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.1,
                children: kWorldThemes.map((t) {
                  final selected = t.id == currentId;
                  return GestureDetector(
                    onTap: () {
                      widget.viewModel.audioService.playStepJingle();
                      widget.viewModel.updateProgress(
                        widget.viewModel.progress.copyWith(bgTheme: t.id),
                      );
                      Navigator.pop(ctx);
                      if (t.id == 'custom') {
                        _openSettings();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: t.heroColors),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? const Color(0xFF7C3AED) : t.heroBorder,
                          width: selected ? 3.5 : 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(t.emoji, style: const TextStyle(fontSize: 26)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.fredoka(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: t.isDark ? Colors.white : const Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showBuddyPickerSheet() {
    widget.viewModel.audioService.playPop();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final currentId = widget.viewModel.progress.buddyAvatar;
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '🐾 Pick Your Math Buddy!',
                style: GoogleFonts.fredoka(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 14),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: kBuddyAvatars.map((b) {
                  final selected = b.id == currentId;
                  return GestureDetector(
                    onTap: () {
                      widget.viewModel.audioService.playStepJingle();
                      widget.viewModel.updateProgress(
                        widget.viewModel.progress.copyWith(buddyAvatar: b.id),
                      );
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: selected ? LinearGradient(colors: b.colors) : null,
                        color: selected ? null : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: selected ? Colors.white : const Color(0xFFE2E8F0),
                          width: 2.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(b.emoji, style: const TextStyle(fontSize: 34)),
                          const SizedBox(height: 4),
                          Text(
                            b.name,
                            style: GoogleFonts.fredoka(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : const Color(0xFF334155),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final progress = vm.progress;
        final world = getWorldThemeById(progress.bgTheme);
        final buddy = getBuddyById(progress.buddyAvatar);
        final curriculum = vm.curriculum;

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              AnimatedWorldBackdrop(
                themeId: progress.bgTheme,
                customBgTop: progress.customBgTop,
                customBgBottom: progress.customBgBottom,
                child: SafeArea(
                  child: Column(
                    children: [
                      _buildTopBar(vm, world, buddy),
                      Expanded(
                        child: vm.isLoading
                            ? const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('🦉', style: TextStyle(fontSize: 56)),
                                    SizedBox(height: 12),
                                    CircularProgressIndicator(),
                                  ],
                                ),
                              )
                            : vm.error != null
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Text(vm.error!),
                                    ),
                                  )
                                : _buildScrollBody(vm, curriculum!, world, buddy),
                      ),
                    ],
                  ),
                ),
              ),
              ConfettiOverlay(burstKey: vm.confettiBurst),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopBar(HomeViewModel vm, WorldTheme world, BuddyAvatar buddy) {
    final audioOn = vm.progress.soundEnabled || vm.progress.jinglesEnabled;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFBAE6FD), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _showBuddyPickerSheet,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: buddy.colors),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(buddy.emoji, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Speed Math',
                  style: GoogleFonts.fredoka(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                    height: 1.0,
                  ),
                ),
                Text(
                  'Adventure',
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF7C3AED),
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          // Theme World quick button
          _PillIconBtn(
            label: world.emoji,
            bg: const Color(0xFFFEF3C7),
            border: const Color(0xFFFCD34D),
            onTap: _showThemePickerSheet,
          ),
          const SizedBox(width: 6),
          // Stars counter pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF59E0B), width: 1.8),
            ),
            child: Text(
              '⭐ ${vm.progress.totalStars}',
              style: GoogleFonts.fredoka(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF92400E),
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Sound quick toggle
          _PillIconBtn(
            label: audioOn ? '🔊' : '🔇',
            bg: audioOn ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
            border: audioOn ? const Color(0xFF4ADE80) : const Color(0xFFCBD5E1),
            onTap: vm.toggleAudioAll,
          ),
          const SizedBox(width: 6),
          // Settings gear
          _PillIconBtn(
            label: '⚙️',
            bg: const Color(0xFFEDE9FE),
            border: const Color(0xFFC4B5FD),
            onTap: _openSettings,
          ),
        ],
      ),
    );
  }

  Widget _buildScrollBody(
    HomeViewModel vm,
    CurriculumData curriculum,
    WorldTheme world,
    BuddyAvatar buddy,
  ) {
    final methods = vm.filteredMethods;
    final continueMethod = vm.continueMethod;
    final firstUnfinished = methods.firstWhere(
      (m) => (vm.progress.methodStars[m.id] ?? 0) == 0,
      orElse: () => methods.isNotEmpty ? methods.first : curriculum.methods.first,
    );

    final headingColor = world.isDark ? Colors.white : const Color(0xFF0F172A);
    final subHeadingColor = world.isDark ? const Color(0xFFC7D2FE) : const Color(0xFF64748B);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 36),
      children: [
        // 1. STORYBOOK SKY HERO + 3D CUBE
        _buildStorybookHero(vm, curriculum, world, buddy, continueMethod),
        const SizedBox(height: 18),

        // 2. FOUR MATH ISLANDS
        Row(
          children: [
            Expanded(
              child: Text(
                '🏝️ Pick a Math Island',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.fredoka(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: headingColor,
                ),
              ),
            ),
            if (vm.selectedOperation != 'all')
              TextButton(
                onPressed: () => vm.setSelectedOperation('all'),
                child: Text(
                  'Show All 4',
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w800,
                    color: world.isDark ? const Color(0xFFFDE047) : const Color(0xFF4F46E5),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.75,
          children: curriculum.operations.map((op) {
            final style = kIslandStyles[op.id]!;
            final count = curriculum.methods.where((m) => m.operation == op.id).length;
            final active = vm.selectedOperation == op.id;
            return ToyButton3D(
              gradient: style.gradient,
              shadowColor: style.borderColor,
              borderColor: active ? Colors.white : Colors.white.withValues(alpha: 0.4),
              borderRadius: 24,
              padding: const EdgeInsets.all(12),
              onTap: () {
                vm.setSelectedOperation(active ? 'all' : op.id);
              },
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(op.emoji, style: const TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          style.islandName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.fredoka(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '$count tricks',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),

        // 3. GRADE FILTER BAR + SEARCH + TRAIL/CARDS TOGGLE
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFBAE6FD), width: 2.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: vm.setSearchQuery,
                      decoration: InputDecoration(
                        hintText: 'Search 60 tricks (e.g. fractions, ×11)...',
                        hintStyle: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700),
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF6366F1)),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Trail vs Cards Toggle
                  GestureDetector(
                    onTap: () => vm.setTrailView(!vm.isTrailView),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFC4B5FD), width: 2),
                      ),
                      child: Text(
                        vm.isTrailView ? '🗺️ Trail' : '🧩 Cards',
                        style: GoogleFonts.fredoka(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF5B21B6),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _GradeChip(
                      label: '✨ All Grades',
                      selected: vm.selectedGrade == 'all',
                      colors: const [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                      onTap: () => vm.setSelectedGrade('all'),
                    ),
                    ...curriculum.grades.map(
                      (g) => _GradeChip(
                        label: '${g.emoji} ${g.label}',
                        selected: vm.selectedGrade == g.id,
                        colors: gradeGradient(g.id),
                        onTap: () => vm.setSelectedGrade(g.id),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 4. GRADE LANDS (DUOLINGO TRAIL OR TOY CARDS)
        if (methods.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                const Text('🦉', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 8),
                Text(
                  'No tricks hiding here!',
                  style: GoogleFonts.fredoka(fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          )
        else
          ...curriculum.grades.map((grade) {
            final landMethods = methods.where((m) => m.gradeId == grade.id).toList();
            if (landMethods.isEmpty) return const SizedBox.shrink();
            return vm.isTrailView
                ? _buildTrailLand(vm, grade, landMethods, firstUnfinished.id)
                : _buildCardsLand(vm, grade, landMethods, headingColor, subHeadingColor);
          }),
      ],
    );
  }

  Widget _buildStorybookHero(
    HomeViewModel vm,
    CurriculumData curriculum,
    WorldTheme world,
    BuddyAvatar buddy,
    MethodMeta? continueMethod,
  ) {
    final heroColors = world.id == 'custom'
        ? [Color(vm.progress.customBgTop), Colors.white, Color(vm.progress.customBgBottom)]
        : world.heroColors;
    final totalPossible = curriculum.totalMethods * 3;
    final pct = (vm.progress.completedCount / math.max(1, curriculum.totalMethods));

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: heroColors,
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: world.heroBorder, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Theme pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFCD34D), width: 2),
            ),
            child: Text(
              '${buddy.emoji} ${world.emoji} ${world.name} • ${curriculum.totalMethods} Fun Tricks!',
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF92400E),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Play, Spin & Master\nSpeed Math! 🚀',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 28,
              height: 1.1,
              fontWeight: FontWeight.w700,
              color: world.isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),

          // Interactive 3D Rotating Math Cube!
          HeroCube3D(
            onRollOperation: (opId) {
              vm.audioService.playCelebration();
              vm.triggerConfetti();
              vm.setSelectedOperation(opId);
            },
            onPlaySurprise: (opId) {
              final pool = curriculum.methods
                  .where((m) => opId == 'all' || m.operation == opId)
                  .toList();
              if (pool.isNotEmpty) {
                _openMethod(pool[_rng.nextInt(pool.length)]);
              }
            },
          ),
          const SizedBox(height: 14),

          // Star Backpack progress pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFDE68A), width: 2),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '🎒 Star Backpack',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '⭐ ${vm.progress.totalStars} / $totalPossible',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFD97706),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: pct.clamp(0.03, 1.0),
                    minHeight: 10,
                    backgroundColor: const Color(0xFFFEF3C7),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF10B981)),
                  ),
                ),
              ],
            ),
          ),
          if (continueMethod != null) ...[
            const SizedBox(height: 14),
            ToyButton3D(
              gradient: const [Color(0xFF34D399), Color(0xFF0EA5E9)],
              shadowColor: const Color(0xFF0369A1),
              borderRadius: 26,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              onTap: () => _openMethod(continueMethod),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Play: ${toFriendlyTitle(continueMethod.methodName)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTrailLand(
    HomeViewModel vm,
    GradeInfo grade,
    List<MethodMeta> methods,
    String firstUnfinishedId,
  ) {
    final gColors = gradeGradient(grade.id);
    final landStars = methods.fold<int>(0, (s, m) => s + (vm.progress.methodStars[m.id] ?? 0));
    const offsets = [0.0, -48.0, -72.0, -32.0, 28.0, 68.0, 44.0, -14.0];

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.93),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: gColors.first.withValues(alpha: 0.5), width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Grade Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gColors),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Text(grade.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        grade.label,
                        style: GoogleFonts.fredoka(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        grade.tagline,
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '⭐ $landStars/${methods.length * 3}',
                    style: GoogleFonts.fredoka(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Winding Stepping-Stone Trail Nodes
          ...List.generate(methods.length, (i) {
            final m = methods[i];
            final stars = vm.progress.methodStars[m.id] ?? 0;
            final island = kIslandStyles[m.operation] ?? kIslandStyles['multiply']!;
            final dx = offsets[i % offsets.length];
            final isStart = m.id == firstUnfinishedId;
            final showChest = (i + 1) % 5 == 0 && i + 1 < methods.length;

            return Column(
              children: [
                Transform.translate(
                  offset: Offset(dx, 0),
                  child: Column(
                    children: [
                      if (isStart)
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'START HERE! 👇',
                            style: GoogleFonts.fredoka(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ToyButton3D(
                        gradient: stars >= 3
                            ? const [Color(0xFFFDE047), Color(0xFFF59E0B)]
                            : island.gradient,
                        shadowColor: stars >= 3 ? const Color(0xFFD97706) : island.borderColor,
                        borderColor: Colors.white,
                        borderRadius: 46,
                        depth: 6,
                        padding: EdgeInsets.zero,
                        onTap: () => _openMethod(m),
                        child: SizedBox(
                          width: 82,
                          height: 82,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(m.badge.icon, style: const TextStyle(fontSize: 36)),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(island.emoji, style: const TextStyle(fontSize: 12)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          3,
                          (s) => Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: s < stars ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        constraints: const BoxConstraints(maxWidth: 210),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                        ),
                        child: Text(
                          toFriendlyTitle(m.methodName),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.fredoka(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (showChest)
                  Container(
                    margin: const EdgeInsets.only(bottom: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFF59E0B), width: 1.8),
                    ),
                    child: Text(
                      '🎁 Treasure Checkpoint! Keep going!',
                      style: GoogleFonts.fredoka(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF92400E),
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCardsLand(
    HomeViewModel vm,
    GradeInfo grade,
    List<MethodMeta> methods,
    Color headingColor,
    Color subColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Text(grade.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      grade.label,
                      style: GoogleFonts.fredoka(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: headingColor,
                      ),
                    ),
                    Text(
                      grade.tagline,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ...methods.map((m) {
          final island = kIslandStyles[m.operation] ?? kIslandStyles['multiply']!;
          final stars = vm.progress.methodStars[m.id] ?? 0;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFBAE6FD), width: 2.5),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              leading: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: island.gradient),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(m.badge.icon, style: const TextStyle(fontSize: 26)),
              ),
              title: Text(
                toFriendlyTitle(m.methodName),
                style: GoogleFonts.fredoka(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.subtitle,
                    style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(
                      3,
                      (s) => Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: s < stars ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
                      ),
                    ),
                  ),
                ],
              ),
              trailing: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF10B981), size: 36),
              onTap: () => _openMethod(m),
            ),
          );
        }),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _PillIconBtn extends StatelessWidget {
  const _PillIconBtn({
    required this.label,
    required this.bg,
    required this.border,
    required this.onTap,
  });

  final String label;
  final Color bg;
  final Color border;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 1.8),
        ),
        child: Text(label, style: const TextStyle(fontSize: 15)),
      ),
    );
  }
}

class _GradeChip extends StatelessWidget {
  const _GradeChip({
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: selected ? LinearGradient(colors: colors) : null,
            color: selected ? null : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: GoogleFonts.fredoka(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : const Color(0xFF334155),
            ),
          ),
        ),
      ),
    );
  }
}
