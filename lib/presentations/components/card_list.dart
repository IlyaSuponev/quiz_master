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

  const ModelCardList({
    super.key,
    required this.repo,
    required this.cardFabric,
    this.cardFabricWithItems,
  });

  @override
  State<ModelCardList<M>> createState() => _ModelCardListState();
}

class _ModelCardListState<M extends Model> extends State<ModelCardList<M>> {
  late final Stream<Result<List<M>>> stream;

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
          return ListView.builder(
            padding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 12.0,
            ),
            itemCount: items.length,
            scrollDirection: Axis.vertical,
            scrollCacheExtent: const ScrollCacheExtent.pixels(250),
            itemBuilder: (context, index) {
              final item = items[index];
              return widget.cardFabricWithItems?.call(item, items) ??
                  widget.cardFabric(item);
            },
          );
        },
        (exception) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red),
                const SizedBox(height: 16.0),
                Text(
                  AppLocalizations.of(context)!
                      .databaseError(exception.toString()),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
