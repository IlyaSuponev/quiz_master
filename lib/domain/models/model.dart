abstract class Model {
  const Model({this.id = 0});

  final int id;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Model &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => Object.hash(runtimeType, id);

  @override
  String toString() => "Model{$runtimeType}(id: $id)";
}