import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/model.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/domain/respositories/model_repository.dart';
import 'package:quiz_master/presentations/components/title_bar.dart';
import 'package:result_dart/result_dart.dart';

abstract class ModelEditForm<M extends Model> extends StatefulWidget {
  final ModelRepository<M> repo;
  final M? model;
  const ModelEditForm.create({
    super.key,
    required this.repo
  }): model = null;
  const ModelEditForm.edit({
    super.key,
    required this.repo,
    required this.model
  });

  @override
  ModelEditFormState<M, ModelEditForm<M>> createState();
}

abstract class ModelEditFormState<M extends Model, F extends ModelEditForm<M>> extends State<F> {
  final formKey = GlobalKey<FormState>();
  bool isSaving = false;

  ResultDart<M, String> buildModel();

  Widget body(BuildContext context);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: titleBar(context: context),
    body: Padding(
      padding: const EdgeInsetsGeometry.all(16),
      child: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: body(context)
              )
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: isSaving ? null :() => Navigator.pop(context), 
                  child: Text(AppLocalizations.of(context)!.cancel)
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: isSaving ? null : _save, 
                  child: Text(AppLocalizations.of(context)!.save)
                )
              ],
            )
          ],
        ),
      )
    )
  );

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  Future<void> _save() async {
    if (isSaving) return;
    final state = formKey.currentState;
    if (state == null) return;
    if (!state.validate()) return;

    final modelResult = buildModel();
    await modelResult.fold(
      (modelToSave) async {
        setState(() => isSaving = true);
        final isEdit = widget.model != null;
        final saveResult = isEdit 
            ? await widget.repo.update(modelToSave) 
            : await widget.repo.create(modelToSave);

        if (!mounted) return;
        setState(() => isSaving = false);
        saveResult.fold(
          (successModel) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
              content: Text(AppLocalizations.of(context)!.savedSuccessfully),
            ),
            );
            Navigator.pop(context, successModel);
          },
          (failure) => _showError(failure.toString()),
        );
      }, 
      (error) async => _showError(error)
    );
  }
}
