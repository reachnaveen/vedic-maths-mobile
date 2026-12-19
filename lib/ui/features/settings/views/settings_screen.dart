import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/services/audio_jingle_service.dart';
import '../../../../data/services/speech_service.dart';
import '../../../core/animated_world_backdrop.dart';
import '../../../core/app_themes.dart';
import '../../../core/toy_button_3d.dart';
import '../../home/view_models/home_view_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.homeViewModel});

  final HomeViewModel homeViewModel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _confirmReset = false;

  @override
  void dispose() {
    widget.homeViewModel.speechService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.homeViewModel,
      builder: (context, _) {
        final vm = widget.homeViewModel;
        final p = vm.progress;

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: AnimatedWorldBackdrop(
            themeId: p.bgTheme,
            customBgTop: p.customBgTop,
            customBgBottom: p.customBgBottom,
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 36),
                children: [
                  // Top Bar
                  Row(
                    children: [
                      ToyButton3D(
                        backgroundColor: Colors.white,
                        shadowColor: const Color(0xFFCBD5E1),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        onTap: () {
                          vm.audioService.playClick();
                          Navigator.of(context).pop();
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.arrow_back_rounded, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              'Back',
                              style: GoogleFonts.fredoka(fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Banner
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF8B5CF6), Color(0xFFEC4899), Color(0xFFF59E0B)],
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '⚙️ Settings & Voices',
                          style: GoogleFonts.fredoka(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Customize your background world, pick a narrator voice, and tune step & victory chimes!',
                          style: GoogleFonts.nunito(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SECTION 1: CUSTOMIZE BACKGROUND WORLD
                  _SectionCard(
                    title: '🎨 Customize Background World',
                    subtitle: 'Switch worlds anytime — or paint your own 2-color sky!',
                    child: Column(
                      children: [
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.9,
                          children: kWorldThemes.map((t) {
                            final selected = p.bgTheme == t.id;
                            return GestureDetector(
                              onTap: () {
                                vm.audioService.playStepJingle();
                                vm.updateProgress(p.copyWith(bgTheme: t.id));
                              },
                              child: Container(
                                padding: const EdgeInsets.all(10),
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
                                    Text(t.emoji, style: const TextStyle(fontSize: 28)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        t.name,
                                        style: GoogleFonts.fredoka(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: t.isDark ? Colors.white : const Color(0xFF1E293B),
                                        ),
                                      ),
                                    ),
                                    if (selected)
                                      Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF7C3AED),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.check_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        if (p.bgTheme == 'custom') ...[
                          const SizedBox(height: 14),
                          _CrayonColorRow(
                            title: 'Top Sky Color',
                            selectedColor: p.customBgTop,
                            onPick: (c) {
                              vm.audioService.playPop();
                              vm.updateProgress(p.copyWith(customBgTop: c));
                            },
                          ),
                          const SizedBox(height: 10),
                          _CrayonColorRow(
                            title: 'Bottom Meadow Color',
                            selectedColor: p.customBgBottom,
                            onPick: (c) {
                              vm.audioService.playPop();
                              vm.updateProgress(p.copyWith(customBgBottom: c));
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // SECTION 2: 3 VOICE PERSONAS
                  _SectionCard(
                    title: '🗣️ Math Narrator Voice',
                    subtitle: 'Reads every Watch Magic step aloud!',
                    trailing: Switch(
                      value: p.voiceEnabled,
                      onChanged: (val) => vm.updateProgress(p.copyWith(voiceEnabled: val)),
                    ),
                    child: Column(
                      children: kVoicePersonas.map((persona) {
                        final selected = p.voicePersona == persona.id;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: selected ? const Color(0xFFF5F3FF) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected ? const Color(0xFF7C3AED) : const Color(0xFFE2E8F0),
                              width: selected ? 2.5 : 1.5,
                            ),
                          ),
                          child: ListTile(
                            leading: Text(persona.emoji, style: const TextStyle(fontSize: 32)),
                            title: Text(
                              persona.name,
                              style: GoogleFonts.fredoka(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              persona.tagline,
                              style: GoogleFonts.nunito(fontSize: 12.5, fontWeight: FontWeight.w700),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF7C3AED), size: 32),
                              onPressed: () => vm.speechService.previewPersona(persona.id),
                            ),
                            onTap: () {
                              vm.audioService.playStepJingle();
                              vm.updateProgress(
                                p.copyWith(voicePersona: persona.id, voiceEnabled: true),
                              );
                              vm.speechService.previewPersona(persona.id);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // SECTION 3: EVENT-ONLY STEP & VICTORY JINGLES (NO CONTINUOUS MUSIC!)
                  _SectionCard(
                    title: '🎵 Step & Victory Jingles',
                    subtitle: 'Plays short celebration chimes after steps & wins — never continuous music!',
                    trailing: Switch(
                      value: p.jinglesEnabled,
                      onChanged: (val) => vm.updateProgress(p.copyWith(jinglesEnabled: val)),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kJingleStyles.map((style) {
                        final selected = p.jingleStyle == style.id;
                        return GestureDetector(
                          onTap: () {
                            vm.updateProgress(p.copyWith(jingleStyle: style.id, jinglesEnabled: true));
                            vm.audioService.playCelebration(overrideStyle: style.id);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected ? const Color(0xFFFEF3C7) : const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              '${style.emoji} ${style.name}',
                              style: GoogleFonts.fredoka(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // SECTION 4: RESET PROGRESS
                  _SectionCard(
                    title: '🔄 Quest Progress',
                    subtitle: 'Stars Earned: ⭐ ${p.totalStars} • Completed Tricks: ${p.completedCount}',
                    child: _confirmReset
                        ? Row(
                            children: [
                              Expanded(
                                child: ToyButton3D(
                                  gradient: const [Color(0xFFF43F5E), Color(0xFFDC2626)],
                                  shadowColor: const Color(0xFF991B1B),
                                  onTap: () {
                                    vm.resetQuestProgress();
                                    setState(() => _confirmReset = false);
                                  },
                                  child: Center(
                                    child: Text(
                                      'Yes, Reset Stars',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              TextButton(
                                onPressed: () => setState(() => _confirmReset = false),
                                child: const Text('Cancel'),
                              ),
                            ],
                          )
                        : TextButton.icon(
                            onPressed: () => setState(() => _confirmReset = true),
                            icon: const Icon(Icons.restart_alt_rounded, color: Color(0xFFE11D48)),
                            label: Text(
                              'Reset All Stars & Progress',
                              style: GoogleFonts.fredoka(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFE11D48),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFBAE6FD), width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.fredoka(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.nunito(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _CrayonColorRow extends StatelessWidget {
  const _CrayonColorRow({
    required this.title,
    required this.selectedColor,
    required this.onPick,
  });

  final String title;
  final int selectedColor;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.fredoka(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kCrayonPresets.map((c) {
            final active = c.colorValue == selectedColor;
            return GestureDetector(
              onTap: () => onPick(c.colorValue),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Color(c.colorValue),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? const Color(0xFF7C3AED) : const Color(0xFF94A3B8),
                    width: active ? 3.5 : 1.5,
                  ),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: const Color(0xFF7C3AED).withValues(alpha: 0.3),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
                child: active
                    ? const Icon(Icons.check_rounded, size: 20, color: Color(0xFF5B21B6))
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
