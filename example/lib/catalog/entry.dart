import 'package:flutter/widgets.dart';

/// Um exemplo do catálogo. O código exibido é o próprio arquivo, lido de
/// `lib/examples/<file>`, por isso cada exemplo tem um arquivo só para ele.
class Example {
  const Example({
    required this.title,
    required this.file,
    required this.child,
    this.description,
  });

  final String title;
  final String? description;
  final String file;
  final Widget child;
}

class Entry {
  const Entry({
    required this.id,
    required this.name,
    required this.description,
    required this.group,
    required this.examples,
  });

  /// Trecho da URL, em kebab-case.
  final String id;
  final String name;
  final String description;
  final EntryGroup group;
  final List<Example> examples;
}

enum EntryGroup {
  actions('Actions'),
  forms('Forms'),
  content('Content'),
  feedback('Feedback'),
  overlays('Overlays'),
  navigation('Navigation');

  const EntryGroup(this.label);

  final String label;
}
