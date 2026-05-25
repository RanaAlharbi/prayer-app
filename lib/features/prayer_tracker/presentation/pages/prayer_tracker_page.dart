import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../cubit/prayer_tracker_cubit.dart';
import '../cubit/prayer_tracker_state.dart';

class PrayerTrackerPage extends StatefulWidget {
  const PrayerTrackerPage({super.key});

  @override
  State<PrayerTrackerPage> createState() => _PrayerTrackerPageState();
}

class _PrayerTrackerPageState extends State<PrayerTrackerPage> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<PrayerTrackerCubit>().loadTodayRecord(authState.user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                DateFormat('EEEE, d MMMM').format(DateTime.now()),
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: BlocBuilder<PrayerTrackerCubit, PrayerTrackerState>(
              builder: (context, state) => _buildBody(context, state, c),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
      BuildContext context, PrayerTrackerState state, AppColors c) {
    if (state is PrayerTrackerLoading || state is PrayerTrackerInitial) {
      return const SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primaryGreen),
        ),
      );
    }
    if (state is PrayerTrackerError) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: c.error, size: 48),
              const SizedBox(height: 12),
              Text(state.message,
                  style: TextStyle(color: c.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (state is PrayerTrackerLoaded) {
      return SliverList(
        delegate: SliverChildListDelegate([
          _buildProgressCard(state, c),
          const SizedBox(height: 16),
          ...PrayerName.values
              .map((prayer) => _buildPrayerTile(context, state, prayer, c)),
        ]),
      );
    }
    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }

  Widget _buildProgressCard(PrayerTrackerLoaded state, AppColors c) {
    final count = state.record.completedCount;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$count / 5 Prayers',
                  style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              Text('${(count / 5 * 100).toInt()}%',
                  style: const TextStyle(
                      color: AppColors.gold, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: count / 5,
              backgroundColor: c.divider,
              color: count == 5 ? AppColors.gold : AppColors.primaryGreen,
              minHeight: 8,
            ),
          ),
          if (count == 5) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(Icons.star, color: AppColors.gold, size: 18),
                SizedBox(width: 6),
                Text('All prayers completed! MashaAllah!',
                    style: TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPrayerTile(BuildContext context, PrayerTrackerLoaded state,
      PrayerName prayer, AppColors c) {
    final isCompleted = state.record.isCompleted(prayer);
    final authState = context.read<AuthBloc>().state;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColors.primaryGreen.withValues(alpha: 0.12)
            : c.card,
        borderRadius: BorderRadius.circular(14),
        border: isCompleted
            ? Border.all(
                color: AppColors.primaryGreen.withValues(alpha: 0.3))
            : null,
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: GestureDetector(
          onTap: () {
            if (authState is AuthAuthenticated) {
              context
                  .read<PrayerTrackerCubit>()
                  .togglePrayer(authState.user.id, prayer);
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isCompleted
                  ? AppColors.primaryGreen
                  : Colors.transparent,
              border: Border.all(
                color: isCompleted ? AppColors.primaryGreen : c.textHint,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: isCompleted
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : null,
          ),
        ),
        title: Text(prayer.displayName,
            style: TextStyle(
                color: isCompleted
                    ? AppColors.primaryGreen
                    : c.textPrimary,
                fontWeight: FontWeight.w500,
                fontSize: 16)),
        trailing: Text(prayer.arabicName,
            style: TextStyle(color: c.textSecondary, fontSize: 18)),
        onTap: () {
          if (authState is AuthAuthenticated) {
            context
                .read<PrayerTrackerCubit>()
                .togglePrayer(authState.user.id, prayer);
          }
        },
      ),
    );
  }
}
