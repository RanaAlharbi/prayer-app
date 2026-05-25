import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/duas_cubit.dart';
import '../cubit/duas_state.dart';

class DuasPage extends StatefulWidget {
  const DuasPage({super.key});

  @override
  State<DuasPage> createState() => _DuasPageState();
}

class _DuasPageState extends State<DuasPage> {
  @override
  void initState() {
    super.initState();
    context.read<DuasCubit>().loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return BlocBuilder<DuasCubit, DuasState>(
      builder: (context, state) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Text(
                  'Daily supplications',
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ),
            ),
            if (state is DuasLoading || state is DuasInitial)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primaryGreen),
                ),
              )
            else if (state is DuasError)
              SliverFillRemaining(
                child: Center(
                  child: Text(state.message,
                      style: TextStyle(color: c.textSecondary)),
                ),
              )
            else if (state is DuasCategoriesLoaded)
              _buildCategories(state.categories, c)
            else if (state is DuasLoaded)
              _buildDuasList(context, state, c),
          ],
        );
      },
    );
  }

  Widget _buildCategories(List<String> categories, AppColors c) {
    final icons = {
      'Morning Azkar': Icons.wb_sunny_outlined,
      'Evening Azkar': Icons.nights_stay_outlined,
      'After Prayer': Icons.mosque_outlined,
      'Sleep & Wake': Icons.bed_outlined,
      'Daily Supplications': Icons.favorite_outline,
    };

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.4,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, i) {
            final cat = categories[i];
            return GestureDetector(
              onTap: () => context.read<DuasCubit>().loadDuas(cat),
              child: Container(
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.divider),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icons[cat] ?? Icons.book_outlined,
                      color: AppColors.primaryGreen,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          childCount: categories.length,
        ),
      ),
    );
  }

  Widget _buildDuasList(BuildContext context, DuasLoaded state, AppColors c) {
    return SliverList(
      delegate: SliverChildListDelegate([
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => context.read<DuasCubit>().loadCategories(),
                child: const Row(
                  children: [
                    Icon(Icons.arrow_back_ios,
                        color: AppColors.primaryGreen, size: 16),
                    Text('Back',
                        style: TextStyle(
                            color: AppColors.primaryGreen, fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                state.category,
                style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16),
              ),
            ],
          ),
        ),
        ...state.duas.map((dua) => _DuaCard(dua: dua)),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _DuaCard extends StatefulWidget {
  final dynamic dua;
  const _DuaCard({required this.dua});

  @override
  State<_DuaCard> createState() => _DuaCardState();
}

class _DuaCardState extends State<_DuaCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  widget.dua.arabic,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 22,
                    height: 1.8,
                    fontFamily: 'serif',
                  ),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 12),
                Divider(color: c.divider),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.dua.transliteration,
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: c.cardLight,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.translate,
                      color: AppColors.primaryGreen, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AnimatedCrossFade(
                      firstChild: Text(
                        'Tap for translation',
                        style: TextStyle(color: c.textHint, fontSize: 12),
                      ),
                      secondChild: Text(
                        widget.dua.translation,
                        style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                            height: 1.5),
                      ),
                      crossFadeState: _expanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 250),
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: c.textHint,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          if (widget.dua.source != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                widget.dua.source!,
                style: TextStyle(color: c.textHint, fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }
}
