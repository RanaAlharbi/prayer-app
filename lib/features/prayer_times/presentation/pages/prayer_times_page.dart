import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/prayer_times_cubit.dart';
import '../cubit/prayer_times_state.dart';

class PrayerTimesPage extends StatefulWidget {
  const PrayerTimesPage({super.key});

  @override
  State<PrayerTimesPage> createState() => _PrayerTimesPageState();
}

class _PrayerTimesPageState extends State<PrayerTimesPage> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    context.read<PrayerTimesCubit>().load();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: () => context.read<PrayerTimesCubit>().load(),
          color: AppColors.primaryGreen,
          backgroundColor: c.card,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildDateHeader(state, c)),
              if (state is PrayerTimesLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primaryGreen),
                  ),
                )
              else if (state is PrayerTimesError)
                SliverFillRemaining(child: _buildError(context, state.message, c))
              else if (state is PrayerTimesLoaded)
                SliverList(
                  delegate: SliverChildListDelegate([
                    _buildNextPrayerCard(state),
                    const SizedBox(height: 8),
                    _buildPrayerList(state, c),
                    const SizedBox(height: 24),
                  ]),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDateHeader(PrayerTimesState state, AppColors c) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEEE').format(_now),
                style: TextStyle(color: c.textSecondary, fontSize: 14),
              ),
              Text(
                DateFormat('d MMMM yyyy').format(_now),
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (state is PrayerTimesLoaded)
            Text(
              state.prayerTimes.cityName.isNotEmpty
                  ? state.prayerTimes.cityName
                  : '${state.prayerTimes.latitude.toStringAsFixed(2)}, ${state.prayerTimes.longitude.toStringAsFixed(2)}',
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
        ],
      ),
    );
  }

  Widget _buildNextPrayerCard(PrayerTimesLoaded state) {
    final next = state.prayerTimes.nextPrayer;
    final timeLeft = state.prayerTimes.timeUntilNextPrayer;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5B21B6), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            next != null ? 'Next Prayer' : 'All prayers done',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            next?.displayName ?? 'Isha',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (next != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.white70, size: 16),
                const SizedBox(width: 4),
                Text(
                  DateFormat('hh:mm a').format(state.prayerTimes.timeFor(next)),
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ],
          if (timeLeft != null) ...[
            const SizedBox(height: 12),
            Text(
              _formatDuration(timeLeft),
              style: const TextStyle(
                color: AppColors.lightGold,
                fontSize: 22,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 4),
            const Text('remaining',
                style: TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ],
      ),
    );
  }

  Widget _buildPrayerList(PrayerTimesLoaded state, AppColors c) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: PrayerName.values.map((prayer) {
          final time = state.prayerTimes.timeFor(prayer);
          final isNext = state.prayerTimes.nextPrayer == prayer;
          final isPast = DateTime.now().isAfter(time);
          return _PrayerTile(
            name: prayer.displayName,
            arabicName: prayer.arabicName,
            time: DateFormat('hh:mm a').format(time),
            isNext: isNext,
            isPast: isPast,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message, AppColors c) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, color: c.textHint, size: 64),
            const SizedBox(height: 16),
            Text(
              'Unable to get prayer times',
              style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(message,
                style: TextStyle(color: c.textSecondary, fontSize: 14),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.read<PrayerTimesCubit>().load(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

class _PrayerTile extends StatelessWidget {
  final String name;
  final String arabicName;
  final String time;
  final bool isNext;
  final bool isPast;

  const _PrayerTile({
    required this.name,
    required this.arabicName,
    required this.time,
    required this.isNext,
    required this.isPast,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isNext
            ? AppColors.primaryGreen.withValues(alpha: 0.15)
            : c.card,
        borderRadius: BorderRadius.circular(14),
        border: isNext
            ? Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.4))
            : null,
      ),
      child: Row(
        children: [
          Text(
            arabicName,
            style: TextStyle(
              fontSize: 18,
              color: isNext ? AppColors.primaryGreen : c.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isNext ? FontWeight.w600 : FontWeight.normal,
              color: isNext ? c.textPrimary : c.textSecondary,
            ),
          ),
          const Spacer(),
          if (isPast && !isNext)
            Icon(Icons.check_circle, color: c.success, size: 16),
          const SizedBox(width: 8),
          Text(
            time,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isNext ? AppColors.gold : c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
