import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/qibla_cubit.dart';
import '../cubit/qibla_state.dart';

class QiblaPage extends StatefulWidget {
  const QiblaPage({super.key});

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  @override
  void initState() {
    super.initState();
    context.read<QiblaCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return BlocBuilder<QiblaCubit, QiblaState>(
      builder: (context, state) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Text(
                  'Point toward Mecca',
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ),
            ),
            SliverFillRemaining(child: _buildContent(context, state, c)),
          ],
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, QiblaState state, AppColors c) {
    if (state is QiblaLoading || state is QiblaInitial) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppColors.primaryGreen),
            const SizedBox(height: 16),
            Text('Getting your location...',
                style: TextStyle(color: c.textSecondary)),
          ],
        ),
      );
    }

    if (state is QiblaError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_off, color: c.textHint, size: 64),
              const SizedBox(height: 16),
              Text('Unable to determine Qibla',
                  style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(state.message,
                  style: TextStyle(color: c.textSecondary),
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => context.read<QiblaCubit>().load(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state is QiblaLoaded) return _buildCompass(state, c);
    return const SizedBox.shrink();
  }

  Widget _buildCompass(QiblaLoaded state, AppColors c) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 280,
              height: 280,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: c.divider, width: 2),
                      color: c.card,
                    ),
                  ),
                  _CardinalLabel(label: 'N', offset: const Offset(0, -120), c: c),
                  _CardinalLabel(label: 'S', offset: const Offset(0, 120), c: c),
                  _CardinalLabel(label: 'E', offset: const Offset(120, 0), c: c),
                  _CardinalLabel(label: 'W', offset: const Offset(-120, 0), c: c),
                  Transform.rotate(
                    angle: state.needleAngle * math.pi / 180,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 4,
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.gold, Color(0xFF1D4ED8)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: AppColors.gold,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 4,
                          height: 60,
                          decoration: BoxDecoration(
                            color: c.textHint,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(
                      -math.sin(state.needleAngle * math.pi / 180) * 95,
                      math.cos(state.needleAngle * math.pi / 180) * 95,
                    ),
                    child: const Text('🕋', style: TextStyle(fontSize: 20)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text('Qibla Direction',
                      style:
                          TextStyle(color: c.textSecondary, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(
                    '${state.qiblaDirection.toStringAsFixed(1)}° from North',
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (state.compassHeading != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Device heading: ${state.compassHeading!.toStringAsFixed(1)}°',
                      style: TextStyle(color: c.textHint, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (state.compassHeading == null)
              Text(
                'Rotate your device to activate the live compass',
                style: TextStyle(color: c.textSecondary, fontSize: 13),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}

class _CardinalLabel extends StatelessWidget {
  final String label;
  final Offset offset;
  final AppColors c;
  const _CardinalLabel(
      {required this.label, required this.offset, required this.c});

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: offset,
      child: Text(
        label,
        style: TextStyle(
          color: c.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
