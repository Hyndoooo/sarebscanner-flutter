import 'package:equatable/equatable.dart';

class ExportedFile extends Equatable {
  final String path;
  final String name;

  const ExportedFile({required this.path, required this.name});

  @override
  List<Object?> get props => [path, name];
}
