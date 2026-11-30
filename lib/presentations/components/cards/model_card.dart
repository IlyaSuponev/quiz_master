import 'package:flutter/material.dart';
import 'package:quiz_master/domain/models/model.dart';

abstract class ModelCard<M extends Model> extends StatelessWidget {
  final M model;
  final void Function(M)? onTap;
  final void Function(M)? onDelete;

  const ModelCard({
    super.key,
    required this.model,
    this.onTap,
    this.onDelete
  });
}