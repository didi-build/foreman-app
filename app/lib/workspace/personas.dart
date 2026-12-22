/// The people in every chat: Foreman, who runs the main chat, and the four personas (ADR 0119).
enum Persona {
  foreman('Foreman'),
  product('Product'),
  designer('Designer'),
  developer('Developer'),
  quality('Quality');

  const Persona(this.displayName);

  final String displayName;
}
