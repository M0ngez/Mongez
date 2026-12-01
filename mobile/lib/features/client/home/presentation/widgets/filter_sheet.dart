import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/features/client/home/presentation/cubit/categories_cubit.dart';
import 'package:mongez/generated/l10n.dart';

class FilterResult {
  final int? categoryId;
  final double? minRating;

  const FilterResult({this.categoryId, this.minRating});
}

Future<FilterResult?> showFilterSheet(
  BuildContext context, {
  int? initialCategoryId,
  double? initialMinRating,
}) {
  return showModalBottomSheet<FilterResult>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _FilterSheet(
      initialCategoryId: initialCategoryId,
      initialMinRating: initialMinRating,
    ),
  );
}

class _FilterSheet extends StatefulWidget {
  final int? initialCategoryId;
  final double? initialMinRating;

  const _FilterSheet({
    this.initialCategoryId,
    this.initialMinRating,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  int? _selectedCategoryId;
  double _minRating = 0;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
    _minRating = widget.initialMinRating ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(lang.filter, style: textTheme.headlineSmall?.copyWith(fontSize: 18)),
          const SizedBox(height: 20),

          // Category
          Text(lang.category, style: textTheme.titleSmall),
          const SizedBox(height: 10),
          BlocBuilder<CategoriesCubit, CategoriesState>(
            builder: (context, state) {
              if (state is! CategoriesSuccess) {
                return const SizedBox();
              }
              final categories = state.categories;
              return SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final isAll = index == 0;
                    final cat = isAll ? null : categories[index - 1];
                    final isSelected = isAll
                        ? _selectedCategoryId == null
                        : _selectedCategoryId == cat!.id;
                    return FilterChip(
                      label: Text(isAll ? lang.allCategories : (cat?.displayName(locale) ?? '')),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() {
                          _selectedCategoryId = isAll ? null : cat!.id;
                        });
                      },
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // Rating filter
          Text(lang.minimumRating, style: textTheme.titleSmall),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _minRating,
                  min: 0,
                  max: 5,
                  divisions: 10,
                  label: _minRating.toStringAsFixed(1),
                  onChanged: (v) => setState(() => _minRating = v),
                ),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  _minRating.toStringAsFixed(1),
                  style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          const SizedBox(height: 24),

          // Apply button — theme primary CTA (height 52, radius 14).
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(
                context,
                FilterResult(
                  categoryId: _selectedCategoryId,
                  minRating: _minRating > 0 ? _minRating : null,
                ),
              ),
              child: Text(lang.applyFilters),
            ),
          ),
        ],
      ),
    );
  }
}
