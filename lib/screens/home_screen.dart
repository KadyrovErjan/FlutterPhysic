import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/explain.dart';
import 'collision_screen.dart';
import 'recoil_screen.dart';
import 'rocket_screen.dart';

/// Меню-прототип: выбор опыта и краткая суть третьего закона.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Gaps.lg, Gaps.xl, Gaps.lg, Gaps.xxxl),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _TopBar(),
                      const SizedBox(height: Gaps.xxl),
                      Text(
                        'Третий закон Ньютона',
                        style: text.displayLarge?.copyWith(fontSize: wide ? 60 : 38),
                      ),
                      const SizedBox(height: Gaps.lg),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Text(
                          'Силы всегда приходят парами: если одно тело толкнуло другое, оно само получило такой же толчок — только в обратную сторону. Выберите опыт и посмотрите, как это работает на канвасе.',
                          style: text.bodyLarge?.copyWith(color: AppColors.muted),
                        ),
                      ),
                      const SizedBox(height: Gaps.xl),
                      _FeaturedCard(
                        onTap: () => _open(context, const CollisionScreen()),
                      ),
                      const SizedBox(height: Gaps.lg),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _ScenarioCard(
                                number: '02',
                                eyebrow: 'ОТДАЧА · ЗАМЕДЛЕНИЕ ×5',
                                title: 'Пружина и две тележки',
                                description:
                                    'Пружина расталкивает тележки: лёгкая набирает больше скорости, тяжёлая — меньше, а импульсы у них равны по модулю.',
                                formula: 'm₁v₁ = −m₂v₂',
                                icon: Icons.swap_horiz_rounded,
                                tint: AppColors.reaction,
                                onTap: () => _open(context, const RecoilScreen()),
                              ),
                            ),
                            const SizedBox(width: Gaps.lg),
                            Expanded(
                              child: _ScenarioCard(
                                number: '03',
                                eyebrow: 'РЕАКТИВНОЕ ДВИЖЕНИЕ',
                                title: 'Ракета в пустоте',
                                description:
                                    'Топливо улетает назад — ракета разгоняется вперёд. Отталкиваться не от чего, кроме собственного газа, и этого достаточно.',
                                formula: 'F = u·μ',
                                icon: Icons.rocket_launch_rounded,
                                tint: AppColors.action,
                                onTap: () => _open(context, const RocketScreen()),
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _ScenarioCard(
                          number: '02',
                          eyebrow: 'ОТДАЧА · ЗАМЕДЛЕНИЕ ×5',
                          title: 'Пружина и две тележки',
                          description:
                              'Пружина расталкивает тележки: лёгкая набирает больше скорости, тяжёлая — меньше, а импульсы у них равны по модулю.',
                          formula: 'm₁v₁ = −m₂v₂',
                          icon: Icons.swap_horiz_rounded,
                          tint: AppColors.reaction,
                          onTap: () => _open(context, const RecoilScreen()),
                        ),
                        const SizedBox(height: Gaps.lg),
                        _ScenarioCard(
                          number: '03',
                          eyebrow: 'РЕАКТИВНОЕ ДВИЖЕНИЕ',
                          title: 'Ракета в пустоте',
                          description:
                              'Топливо улетает назад — ракета разгоняется вперёд. Отталкиваться не от чего, кроме собственного газа, и этого достаточно.',
                          formula: 'F = u·μ',
                          icon: Icons.rocket_launch_rounded,
                          tint: AppColors.action,
                          onTap: () => _open(context, const RocketScreen()),
                        ),
                      ],
                      const SizedBox(height: Gaps.xxxl),
                      const ExplainCard(
                        title: 'Почему третий закон работает',
                        points: [
                          ExplainPoint(
                            'Сила — это всегда взаимодействие',
                            'Не бывает силы «в одну сторону»: любое действие одного тела на другое сопровождается равным по модулю и противоположным по направлению противодействием.',
                          ),
                          ExplainPoint(
                            'Отсюда следует сохранение импульса',
                            'Из F₁₂ = −F₂₁ выходит m₁·a₁ = −m₂·a₂. Сколько импульса получило одно тело, столько же потеряло другое, поэтому импульс замкнутой системы не меняется.',
                          ),
                          ExplainPoint(
                            'Работает для любых сил',
                            'Контакт, пружина, тяга, гравитация, электричество и магнетизм подчиняются одному правилу: силы рождаются только парами и в инерциальных системах отсчёта.',
                          ),
                        ],
                        examples: [
                          'столкновения',
                          'отдача ружья',
                          'реактивные двигатели',
                          'шаг и прыжок',
                          'лодка и весло',
                          'два магнита',
                        ],
                        takeaway:
                            'Третий закон — про симметрию: ни одно тело не может изменить импульс другого, не изменив свой собственный.',
                      ),
                      const SizedBox(height: Gaps.xl),
                      Text(
                        'Движок: симплектический Эйлер · мягкий контакт · 16 подшагов на кадр · отрисовка на Flutter Canvas',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            '3',
            style: text.headlineSmall?.copyWith(color: AppColors.surface, height: 1),
          ),
        ),
        const SizedBox(width: Gaps.md),
        Expanded(
          child: Text(
            'ФИЗИКА · 2D-ЛАБОРАТОРИЯ',
            style: text.labelSmall?.copyWith(color: AppColors.ink),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(Radii.pill),
            border: Border.all(color: AppColors.border),
          ),
          child: Text('3 опыта', style: text.labelLarge),
        ),
      ],
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(20),
        boxShadow: Shadows.high,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          hoverColor: AppColors.surface.withValues(alpha: 0.06),
          focusColor: AppColors.surface.withValues(alpha: 0.12),
          splashColor: AppColors.surface.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(Gaps.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '01',
                      style: text.displayMedium?.copyWith(
                        color: AppColors.action,
                        fontSize: 44,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.compare_arrows_rounded,
                        color: AppColors.surface,
                        size: 26,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Gaps.xl),
                Text(
                  'УДАР · ЗАМЕДЛЕНИЕ В 4 РАЗА',
                  style: text.labelSmall?.copyWith(color: AppColors.surface.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: Gaps.sm),
                Text(
                  'Столкновение дисков',
                  style: text.displayMedium?.copyWith(color: AppColors.surface),
                ),
                const SizedBox(height: Gaps.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Text(
                    'Два тела сходятся на гладком рельсе. В момент удара на канвасе видны равные и противоположные силы, а полоса импульса показывает, что сумма p₁ + p₂ не меняется.',
                    style: text.bodyLarge?.copyWith(color: AppColors.surface.withValues(alpha: 0.82)),
                  ),
                ),
                const SizedBox(height: Gaps.xl),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Radii.pill),
                        border: Border.all(color: AppColors.surface.withValues(alpha: 0.28)),
                      ),
                      child: Text(
                        'F₁₂ = −F₂₁',
                        style: text.labelLarge?.copyWith(
                          color: AppColors.surface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Открыть опыт',
                      style: text.labelLarge?.copyWith(color: AppColors.surface),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_rounded, color: AppColors.surface, size: 20),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({
    required this.number,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.formula,
    required this.icon,
    required this.tint,
    required this.onTap,
  });

  final String number;
  final String eyebrow;
  final String title;
  final String description;
  final String formula;
  final IconData icon;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: AppColors.border),
        boxShadow: Shadows.low,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          hoverColor: AppColors.ink.withValues(alpha: 0.035),
          focusColor: AppColors.ink.withValues(alpha: 0.08),
          splashColor: AppColors.ink.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(Gaps.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      number,
                      style: text.displayMedium?.copyWith(color: AppColors.border, fontSize: 36),
                    ),
                    const Spacer(),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: tint.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: tint, size: 24),
                    ),
                  ],
                ),
                const SizedBox(height: Gaps.lg),
                Text(eyebrow, style: text.labelSmall),
                const SizedBox(height: 6),
                Text(title, style: text.headlineSmall),
                const SizedBox(height: Gaps.sm),
                Text(description, style: text.bodyMedium?.copyWith(color: AppColors.muted)),
                const SizedBox(height: Gaps.lg),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(Radii.pill),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        formula,
                        style: text.labelLarge?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
