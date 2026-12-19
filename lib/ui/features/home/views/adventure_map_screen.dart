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
    final dark = world.isDark;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: dark
            ? const LinearGradient(
                colors: [Color(0xE8240B4C), Color(0xE8171347)],
              )
            : null,
        color: dark ? null : Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: dark ? world.accentGlow.withValues(alpha: 0.85) : const Color(0xFFBAE6FD),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (dark ? world.accentGlow : Colors.black).withValues(alpha: dark ? 0.35 : 0.10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _showBuddyPickerSheet,
            child: Tooltip(
              message: 'Pick your Math Buddy',
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: buddy.colors),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFFFEF08A), width: 2.2),
                      boxShadow: [
                        BoxShadow(
                          color: buddy.colors.last.withValues(alpha: 0.45),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(buddy.emoji, style: const TextStyle(fontSize: 23)),
                  ),
                  Positioned(
                    right: -3,
                    bottom: -3,
                    child: Container(
                      width: 17,
                      height: 17,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDE047),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF1E1B4B), width: 1.5),
                      ),
                      child: const Icon(Icons.edit_rounded, size: 9, color: Color(0xFF1E1B4B)),
                    ),
                  ),
                ],
              ),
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
                    fontSize: 17.5,
                    fontWeight: FontWeight.w700,
                    color: dark ? Colors.white : const Color(0xFF0F172A),
                    height: 1.0,
                  ),
                ),
                Text(
                  'Adventure',
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: dark ? const Color(0xFFFDE047) : const Color(0xFF7C3AED),
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          // Theme World quick button
          _PillIconBtn(
            label: world.emoji,
            tooltip: 'Change World',
            bg: dark ? const Color(0xFF3B1370) : const Color(0xFFFEF3C7),
            border: const Color(0xFFFDE047),
            onTap: _showThemePickerSheet,
          ),
          const SizedBox(width: 5),
          // Glowing Stars counter pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD60A), Color(0xFFFF9F1C)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 1.8),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF9F1C).withValues(alpha: 0.45),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Text(
              '⭐ ${vm.progress.totalStars}',
              style: GoogleFonts.fredoka(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF451A03),
              ),
            ),
          ),
          const SizedBox(width: 5),
          // Sound quick toggle
          _PillIconBtn(
            label: audioOn ? '🔊' : '🔇',
            tooltip: audioOn ? 'Mute Sounds' : 'Turn On Sounds',
            bg: audioOn
                ? (dark ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7))
                : (dark ? const Color(0xFF334155) : const Color(0xFFF1F5F9)),
            border: audioOn ? const Color(0xFF34D399) : const Color(0xFF94A3B8),
            onTap: vm.toggleAudioAll,
          ),
          const SizedBox(width: 5),
          // Settings gear
          _PillIconBtn(
            label: '⚙️',
            tooltip: 'Settings & Voices',
            bg: dark ? const Color(0xFF4C1D95) : const Color(0xFFEDE9FE),
            border: const Color(0xFFE879F9),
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
            final opMethods = curriculum.methods.where((m) => m.operation == op.id).toList();
            final count = opMethods.length;
            final opStars = opMethods.fold<int>(
              0,
              (s, m) => s + (vm.progress.methodStars[m.id] ?? 0),
            );
            final active = vm.selectedOperation == op.id;
            return ToyButton3D(
              gradient: style.gradient,
              shadowColor: style.borderColor,
              borderColor: active ? Colors.white : Colors.white.withValues(alpha: 0.4),
              borderRadius: 24,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              onTap: () {
                vm.setSelectedOperation(active ? 'all' : op.id);
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        alignment: Alignment.center,
                        child: Text(op.emoji, style: const TextStyle(fontSize: 21)),
                      ),
                      const SizedBox(width: 8),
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
                                fontSize: 13.8,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              opStars > 0 ? '$count tricks • ⭐$opStars' : '$count tricks',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white.withValues(alpha: 0.94),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (active)
                    Positioned(
                      top: -6,
                      right: -6,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: style.borderColor,
                        ),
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
            gradient: world.isDark
                ? const LinearGradient(
                    colors: [Color(0xEB220B4A), Color(0xEB181548)],
                  )
                : null,
            color: world.isDark ? null : Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: world.isDark ? const Color(0xFF38BDF8) : const Color(0xFFBAE6FD),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: (world.isDark ? const Color(0xFF38BDF8) : Colors.black)
                    .withValues(alpha: world.isDark ? 0.25 : 0.06),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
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
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: world.isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Find a trick (fractions, ×11)...',
                        hintStyle: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: world.isDark ? const Color(0xFFC4B5FD) : const Color(0xFF94A3B8),
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: world.isDark ? const Color(0xFF38BDF8) : const Color(0xFF6366F1),
                        ),
                        suffixIcon: vm.searchQuery.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear search',
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 20,
                                  color: world.isDark
                                      ? const Color(0xFFE2E8F0)
                                      : const Color(0xFF64748B),
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  vm.setSearchQuery('');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: world.isDark
                            ? Colors.white.withValues(alpha: 0.12)
                            : const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF2E93), Color(0xFF7C3AED)],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFFEF08A), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF2E93).withValues(alpha: 0.35),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Text(
                        vm.isTrailView ? '🗺️ Trail' : '🧩 Cards',
                        style: GoogleFonts.fredoka(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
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
                      isDark: world.isDark,
                      colors: const [Color(0xFFFF2E93), Color(0xFF7C3AED)],
                      onTap: () => vm.setSelectedGrade('all'),
                    ),
                    ...curriculum.grades.map(
                      (g) => _GradeChip(
                        label: '${g.emoji} ${g.label}',
                        selected: vm.selectedGrade == g.id,
                        isDark: world.isDark,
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
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFBAE6FD), width: 2.5),
            ),
            child: Column(
              children: [
                Text(buddy.emoji, style: const TextStyle(fontSize: 52)),
                const SizedBox(height: 8),
                Text(
                  'No tricks hiding here!',
                  style: GoogleFonts.fredoka(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Let\'s clear the filters to see all 60 fun math tricks.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 14),
                ToyButton3D(
                  gradient: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                  shadowColor: const Color(0xFF6D28D9),
                  onTap: () {
                    _searchController.clear();
                    vm.setSearchQuery('');
                    vm.setSelectedOperation('all');
                    vm.setSelectedGrade('all');
                  },
                  child: Text(
                    'Show All Tricks ✨',
                    style: GoogleFonts.fredoka(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...curriculum.grades.map((grade) {
            final landMethods = methods.where((m) => m.gradeId == grade.id).toList();
            if (landMethods.isEmpty) return const SizedBox.shrink();
            return vm.isTrailView
                ? _buildTrailLand(vm, world, grade, landMethods, firstUnfinished.id)
                : _buildCardsLand(vm, world, grade, landMethods, headingColor, subHeadingColor);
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
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: heroColors,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: world.heroBorder, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: world.accentGlow.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28.5),
        child: Stack(
          children: [
            // Radiant arcade sunburst rays behind the 3D cube
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _HeroSunburstPainter()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  // Glowing Theme Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E0B42).withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFDE047), width: 2),
                    ),
                    child: Text(
                      '${buddy.emoji} ${world.emoji} ${world.name} • ${curriculum.totalMethods} Fun Tricks!',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFFEF08A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Play, Spin & Master\nSpeed Math! 🚀',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.fredoka(
                      fontSize: 28,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      shadows: const [
                        Shadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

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

                  // Glowing Star Backpack progress pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A0536).withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFDE047), width: 2),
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
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '⭐ ${vm.progress.totalStars} / $totalPossible',
                              style: GoogleFonts.nunito(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFFFDE047),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: pct.clamp(0.04, 1.0),
                            minHeight: 11,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            valueColor: const AlwaysStoppedAnimation(Color(0xFF00F5A0)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (continueMethod != null) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ToyButton3D(
                            gradient: const [Color(0xFF00E676), Color(0xFF00B0FF)],
                            shadowColor: const Color(0xFF0284C7),
                            glowColor: const Color(0xFF00E676),
                            borderColor: Colors.white,
                            borderRadius: 26,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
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
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Tooltip(
                          message: 'Surprise random trick!',
                          child: ToyButton3D(
                            gradient: const [Color(0xFFFFD60A), Color(0xFFFF6D00)],
                            shadowColor: const Color(0xFFC2410C),
                            glowColor: const Color(0xFFFFD60A),
                            borderColor: Colors.white,
                            borderRadius: 22,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            onTap: () {
                              final pool = curriculum.methods;
                              if (pool.isNotEmpty) {
                                _openMethod(pool[_rng.nextInt(pool.length)]);
                              }
                            },
                            child: const Text('🎲', style: TextStyle(fontSize: 21)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrailLand(
    HomeViewModel vm,
    WorldTheme world,
    GradeInfo grade,
    List<MethodMeta> methods,
    String firstUnfinishedId,
  ) {
    final gColors = gradeGradient(grade.id);
    final landStars = methods.fold<int>(0, (s, m) => s + (vm.progress.methodStars[m.id] ?? 0));
    final landMaxStars = math.max(1, methods.length * 3);
    final landPct = (landStars / landMaxStars).clamp(0.0, 1.0);
    final dark = world.isDark;
    const offsets = [0.0, -48.0, -72.0, -32.0, 28.0, 68.0, 44.0, -14.0];

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: dark
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xE0210A46), Color(0xE013103A)],
              )
            : null,
        color: dark ? null : Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: dark ? gColors.first.withValues(alpha: 0.85) : gColors.first.withValues(alpha: 0.55),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: (dark ? gColors.first : Colors.black).withValues(alpha: dark ? 0.28 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Grade Banner with mini progress bar
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gColors),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                Row(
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
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: math.max(landPct, 0.04),
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.28),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFFFEF08A)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Winding Stepping-Stone Trail Nodes with dotted connectors
          ...List.generate(methods.length, (i) {
            final m = methods[i];
            final stars = vm.progress.methodStars[m.id] ?? 0;
            final island = kIslandStyles[m.operation] ?? kIslandStyles['multiply']!;
            final dx = offsets[i % offsets.length];
            final nextDx = i + 1 < methods.length ? offsets[(i + 1) % offsets.length] : dx;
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
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF7C3AED).withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            'START HERE! 👇',
                            style: GoogleFonts.fredoka(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      Container(
                        padding: isStart ? const EdgeInsets.all(5) : EdgeInsets.zero,
                        decoration: isStart
                            ? BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFEC4899).withValues(alpha: 0.55),
                                  width: 3,
                                ),
                              )
                            : null,
                        child: ToyButton3D(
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
                            width: 84,
                            height: 84,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Text(m.badge.icon, style: const TextStyle(fontSize: 36)),
                                Positioned(
                                  top: 3,
                                  right: 3,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      stars >= 3 ? '👑' : island.emoji,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
                            size: 19,
                            color: s < stars ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        constraints: const BoxConstraints(maxWidth: 215),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: dark
                              ? (stars >= 3
                                  ? const Color(0xFF451A03)
                                  : Colors.white.withValues(alpha: 0.12))
                              : (stars >= 3 ? const Color(0xFFFFFBEB) : Colors.white),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: stars >= 3
                                ? const Color(0xFFFDE047)
                                : (dark
                                    ? Colors.white.withValues(alpha: 0.28)
                                    : const Color(0xFFE2E8F0)),
                            width: 1.6,
                          ),
                        ),
                        child: Text(
                          toFriendlyTitle(m.methodName),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.fredoka(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: dark ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (i + 1 < methods.length)
                  SizedBox(
                    height: 24,
                    width: 220,
                    child: CustomPaint(
                      painter: _TrailConnectorPainter(
                        fromDx: dx,
                        toDx: nextDx,
                        color: stars > 0
                            ? const Color(0xFFFDE047)
                            : (dark ? const Color(0xFF38BDF8) : gColors.first.withValues(alpha: 0.55)),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 10),
                if (showChest)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFF59E0B), width: 1.8),
                    ),
                    child: Text(
                      '🎁 Treasure Checkpoint! Keep going!',
                      style: GoogleFonts.fredoka(
                        fontSize: 12.5,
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
    WorldTheme world,
    GradeInfo grade,
    List<MethodMeta> methods,
    Color headingColor,
    Color subColor,
  ) {
    final dark = world.isDark;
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
          final levelLabel = m.difficulty <= 1
              ? '🌱 Starter'
              : (m.difficulty == 2 ? '⚡ Speedy' : '🚀 Super');
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              gradient: dark
                  ? const LinearGradient(
                      colors: [Color(0xEB220B4A), Color(0xEB171347)],
                    )
                  : null,
              color: dark ? null : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: stars >= 3
                    ? const Color(0xFFFDE047)
                    : island.gradient.first.withValues(alpha: 0.85),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: (dark ? island.gradient.first : Colors.black)
                      .withValues(alpha: dark ? 0.22 : 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              leading: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: island.gradient),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: island.borderColor.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(m.badge.icon, style: const TextStyle(fontSize: 27)),
              ),
              title: Text(
                toFriendlyTitle(m.methodName),
                style: GoogleFonts.fredoka(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: dark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.subtitle,
                    style: GoogleFonts.nunito(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: dark ? const Color(0xFFC4B5FD) : const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      ...List.generate(
                        3,
                        (s) => Icon(
                          Icons.star_rounded,
                          size: 17,
                          color: s < stars
                              ? const Color(0xFFFDE047)
                              : (dark ? Colors.white24 : const Color(0xFFCBD5E1)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: dark ? Colors.white.withValues(alpha: 0.14) : island.softBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          levelLabel,
                          style: GoogleFonts.nunito(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: dark ? const Color(0xFFFEF08A) : island.borderColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00E676), Color(0xFF00B0FF)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
              ),
              onTap: () => _openMethod(m),
            ),
          );
        }),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _HeroSunburstPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.44);
    final radius = size.longestSide * 0.85;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;

    const rayCount = 12;
    const step = (2 * math.pi) / rayCount;
    for (var i = 0; i < rayCount; i++) {
      final a1 = i * step;
      final a2 = a1 + step * 0.42;
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(center.dx + math.cos(a1) * radius, center.dy + math.sin(a1) * radius)
        ..lineTo(center.dx + math.cos(a2) * radius, center.dy + math.sin(a2) * radius)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TrailConnectorPainter extends CustomPainter {
  const _TrailConnectorPainter({
    required this.fromDx,
    required this.toDx,
    required this.color,
  });

  final double fromDx;
  final double toDx;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final start = Offset(cx + fromDx, 0);
    final end = Offset(cx + toDx, size.height);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const dots = 4;
    for (var i = 1; i <= dots; i++) {
      final t = i / (dots + 1);
      final p = Offset.lerp(start, end, t)!;
      canvas.drawCircle(p, 3.6, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TrailConnectorPainter oldDelegate) =>
      oldDelegate.fromDx != fromDx ||
      oldDelegate.toDx != toDx ||
      oldDelegate.color != color;
}

class _PillIconBtn extends StatelessWidget {
  const _PillIconBtn({
    required this.label,
    required this.bg,
    required this.border,
    required this.onTap,
    this.tooltip,
  });

  final String label;
  final Color bg;
  final Color border;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final btn = GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 40, minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 1.8),
        ),
        child: Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: btn) : btn;
  }
}

class _GradeChip extends StatelessWidget {
  const _GradeChip({
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
    this.isDark = false,
  });

  final String label;
  final bool selected;
  final List<Color> colors;
  final VoidCallback onTap;
  final bool isDark;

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
            color: selected
                ? null
                : (isDark ? Colors.white.withValues(alpha: 0.12) : const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? Colors.white.withValues(alpha: 0.85)
                  : (isDark ? Colors.white24 : Colors.transparent),
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.fredoka(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : (isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155)),
            ),
          ),
        ),
      ),
    );
  }
}
