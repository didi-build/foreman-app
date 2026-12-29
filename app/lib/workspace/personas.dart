/// The people in every chat: Foreman, who runs the main chat, the personas (ADR 0119), and the
/// team, when they decided something together.
enum Persona {
  foreman('Foreman'),
  product('Product'),
  designer('Designer'),
  developer('Developer'),
  quality('Quality'),
  platform('Platform'),
  team('The team');

  const Persona(this.displayName);

  final String displayName;
}

/// "Product, Designer and Quality".
String listNames(List<Persona> personas) {
  final names = [for (final persona in personas) persona.displayName];
  if (names.length < 2) return names.join();
  return '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
}
