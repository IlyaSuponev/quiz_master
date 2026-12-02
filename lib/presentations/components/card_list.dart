import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:quiz_master/presentations/components/cards/model_card.dart';
import 'package:result_dart/result_dart.dart';

class ModelCardList<M extends Model> extends StatefulWidget {
  final ModelRepository<M> repo;
  final ModelCard<M> Function(M) cardFabric;
  final Widget Function(M, List<M>)? cardFabricWithItems;
  final String Function(M)? searchText;
  final String? searchHint;
  final List<ModelCardListFilter<M>> filters;

  const ModelCardList({
    super.key,
    required this.repo,
    required this.cardFabric,
    this.cardFabricWithItems,
    this.searchText,
    this.searchHint,
    this.filters = const [],
  });

  @override
  State<ModelCardList<M>> createState() => _ModelCardListState();
}

class ModelCardListFilter<M> {
  const ModelCardListFilter({required this.label, required this.matches});

  final String label;
  final bool Function(M item, List<M> allItems) matches;
}

class _ModelCardListState<M extends Model> extends State<ModelCardList<M>> {
  late final Stream<Result<List<M>>> stream;
  final _searchController = TextEditingController();
  var _selectedFilter = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    stream = widget.repo.watch();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: stream,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError || !snapshot.hasData) {
        return Center(
          child: Text(AppLocalizations.of(context)!.cannotLoadElements),
        );
      }
      return snapshot.data!.fold(
        (items) {
          if (items.isEmpty) {
            return Center(child: Text(AppLocalizations.of(context)!.emptyList));
          }
          final l10n = AppLocalizations.of(context)!;
          final query = _searchController.text.trim().toLowerCase();
          final visibleItems = items.where((item) {
            final matchesSearch =
                widget.searchText == null ||
                query.isEmpty ||
                widget.searchText!(item).toLowerCase().contains(query);
            final matchesFilter =
                widget.filters.isEmpty ||
                _selectedFilter >= widget.filters.length ||
                widget.filters[_selectedFilter].matches(item, items);
            return matchesSearch && matchesFilter;
          }).toList();
          return Column(
            children: [
              if (widget.searchText != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: widget.searchHint ?? l10n.search,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.clearSearch,
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.clear),
                            ),
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              if (widget.filters.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                  child: DropdownButtonFormField<int>(
                    initialValue: _selectedFilter,
                    decoration: InputDecoration(
                      labelText: l10n.filters,
                      prefixIcon: const Icon(Icons.filter_list),
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      for (
                        var index = 0;
                        index < widget.filters.length;
                        index++
                      )
                        DropdownMenuItem(
                          value: index,
                          child: Text(widget.filters[index].label),
                        ),
                    ],
                    onChanged: (value) => setState(() {
                      _selectedFilter = value ?? 0;
                    }),
                  ),
                ),
              Expanded(
                child: visibleItems.isEmpty
                    ? Center(child: Text(l10n.noSearchResults))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        itemCount: visibleItems.length,
                        scrollDirection: Axis.vertical,
                        scrollCacheExtent: const ScrollCacheExtent.pixels(250),
                        itemBuilder: (context, index) {
                          final item = visibleItems[index];
                          return widget.cardFabricWithItems?.call(
                                item,
                                items,
                              ) ??
                              widget.cardFabric(item);
                        },
                      ),
              ),
            ],
          );
        },
        (exception) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16.0),
                Text(
                  AppLocalizations.of(context)!
                      .databaseError(exception.toString()),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
