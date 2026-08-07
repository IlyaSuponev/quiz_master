import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';

void showDeleteConfirmationDialog<M extends Model>(
    BuildContext context, 
    ModelRepository<M> repo, 
    M model,
    String Function(M) toName,
  ) {
    final itemName = model.runtimeType.toString().toLowerCase();
    showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Deleting"),
          content: Text("You are sure that you whant to delete $itemName:\n'${toName(model)}'?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete"),
            ),
          ],
        );
      },
    ).then((bool? isConfirmed) async {
      if (isConfirmed == true) {
        final result = await repo.delete(model);

        result.fold(
          (isDeleted) {
            if (isDeleted && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Item success deleted')),
              );
            }
          },
          (exception) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Delete error: ${exception.toString().replaceAll('Exception: ', '')}'),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 4),
                ),
              );
            }
          },
        );
      }
    });
  }