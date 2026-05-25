import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/surah_entity.dart';
import '../cubit/quran_cubit.dart';
import '../cubit/quran_state.dart';

class QuranPage extends StatefulWidget {
  const QuranPage({super.key});

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<QuranCubit>().loadSurahs();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        if (state is QuranInitial || state is QuranLoadingSurahs) {
          return _buildLoading(context, 'Loading surahs...');
        }
        if (state is QuranSurahsLoaded) {
          return _buildSurahList(context, state.surahs);
        }
        if (state is QuranLoadingAyahs) {
          return _buildLoadingAyahs(context, state.surah);
        }
        if (state is QuranAyahsLoaded) {
          return _buildReader(context, state);
        }
        if (state is QuranError) {
          return _buildError(context, state.message);
        }
        return const SizedBox.shrink();
      },
    );
  }

  // ── Surah list ──────────────────────────────────────────────────────────────

  Widget _buildSurahList(BuildContext context, List<SurahEntity> surahs) {
    final c = AppColors.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            style: TextStyle(color: c.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search surah...',
              prefixIcon: Icon(Icons.search, color: c.textHint),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: c.divider),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: c.divider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primaryGreen),
              ),
            ),
            onChanged: (q) => setState(() => _searchQuery = q.toLowerCase()),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            itemCount: _filtered(surahs).length,
            itemBuilder: (context, i) {
              final surah = _filtered(surahs)[i];
              return _SurahTile(
                surah: surah,
                onTap: () => context.read<QuranCubit>().loadAyahs(surah),
              );
            },
          ),
        ),
      ],
    );
  }

  List<SurahEntity> _filtered(List<SurahEntity> all) {
    if (_searchQuery.isEmpty) return all;
    return all
        .where((s) =>
            s.englishName.toLowerCase().contains(_searchQuery) ||
            s.englishMeaning.toLowerCase().contains(_searchQuery) ||
            s.number.toString().contains(_searchQuery))
        .toList();
  }

  // ── Ayah reader ─────────────────────────────────────────────────────────────

  Widget _buildReader(BuildContext context, QuranAyahsLoaded state) {
    return Column(
      children: [
        _buildReaderHeader(context, state.surah),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: state.surah.number == 9
                ? state.ayahs.length
                : state.ayahs.length + 1,
            itemBuilder: (context, i) {
              if (state.surah.number != 9 && i == 0) {
                return _BismillahCard();
              }
              final ayah = state.surah.number == 9
                  ? state.ayahs[i]
                  : state.ayahs[i - 1];
              return _AyahCard(ayah: ayah);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildReaderHeader(BuildContext context, SurahEntity surah) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios,
                color: AppColors.primaryGreen, size: 20),
            onPressed: () => context.read<QuranCubit>().backToSurahList(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(surah.englishName,
                    style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                Text(
                  '${surah.numberOfAyahs} ayahs · ${surah.revelationType}',
                  style: TextStyle(color: c.textHint, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(surah.name,
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 22,
                fontFamily: 'serif',
              )),
        ],
      ),
    );
  }

  // ── Shared states ───────────────────────────────────────────────────────────

  Widget _buildLoading(BuildContext context, String message) {
    final c = AppColors.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
              colors: AppColors.primaryGradient,
            ).createShader(b),
            child:
                const CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
          ),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(color: c.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildLoadingAyahs(BuildContext context, SurahEntity surah) {
    return Column(
      children: [
        _buildReaderHeader(context, surah),
        Expanded(
            child: _buildLoading(
                context, 'Loading ${surah.englishName}...')),
      ],
    );
  }

  Widget _buildError(BuildContext context, String message) {
    final c = AppColors.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, color: c.textHint, size: 64),
            const SizedBox(height: 16),
            Text('Could not load Quran',
                style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(message,
                style: TextStyle(color: c.textSecondary, fontSize: 13),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.read<QuranCubit>().loadSurahs(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Surah tile ────────────────────────────────────────────────────────────────

class _SurahTile extends StatelessWidget {
  final SurahEntity surah;
  final VoidCallback onTap;
  const _SurahTile({required this.surah, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: AppColors.primaryGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text('${surah.number}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(surah.englishName,
                      style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(surah.englishMeaning,
                          style: TextStyle(
                              color: c.textSecondary, fontSize: 12)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: surah.revelationType == 'Meccan'
                              ? AppColors.primaryGreen.withValues(alpha: 0.15)
                              : AppColors.gold.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          surah.revelationType,
                          style: TextStyle(
                            color: surah.revelationType == 'Meccan'
                                ? AppColors.primaryGreen
                                : AppColors.gold,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(surah.name,
                    style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 18,
                        fontFamily: 'serif')),
                const SizedBox(height: 2),
                Text('${surah.numberOfAyahs} ayahs',
                    style: TextStyle(color: c.textHint, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bismillah card ────────────────────────────────────────────────────────────

class _BismillahCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3B1A6E), Color(0xFF0F2A5C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: const Text(
        'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ',
        style: TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontFamily: 'serif',
          height: 1.8,
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
      ),
    );
  }
}

// ── Ayah card ────────────────────────────────────────────────────────────────

class _AyahCard extends StatefulWidget {
  final AyahEntity ayah;
  const _AyahCard({required this.ayah});

  @override
  State<_AyahCard> createState() => _AyahCardState();
}

class _AyahCardState extends State<_AyahCard> {
  bool _showTranslation = true;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: AppColors.primaryGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text('${widget.ayah.numberInSurah}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () =>
                      setState(() => _showTranslation = !_showTranslation),
                  child: Icon(
                    _showTranslation
                        ? Icons.translate
                        : Icons.translate_outlined,
                    color: _showTranslation
                        ? AppColors.primaryGreen
                        : c.textHint,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Text(
              widget.ayah.arabic,
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 24,
                height: 2.0,
                fontFamily: 'serif',
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
          ),
          if (_showTranslation)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: c.cardLight,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                ),
              ),
              child: Text(
                widget.ayah.translation,
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
