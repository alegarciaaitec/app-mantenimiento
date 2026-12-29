// Mismos valores que los enums del schema.prisma de api-mantenimiento.
// `api` es el texto que viaja en el JSON; `label` es el que ve el usuario.

enum EstadoEquipo {
  operativo('OPERATIVO', 'Operativo'),
  enMantenimiento('EN_MANTENIMIENTO', 'En mantenimiento');

  const EstadoEquipo(this.api, this.label);
  final String api;
  final String label;

  static EstadoEquipo desdeApi(String valor) =>
      values.firstWhere((e) => e.api == valor);
}

enum Rol {
  admin('ADMIN', 'ADMIN'),
  tecnico('TECNICO', 'TECNICO');

  const Rol(this.api, this.label);
  final String api;
  final String label;

  static Rol desdeApi(String valor) =>
      values.firstWhere((r) => r.api == valor, orElse: () => tecnico);
}

enum TipoMantenimiento {
  preventivo('PREVENTIVO', 'Preventivo'),
  correctivo('CORRECTIVO', 'Correctivo');

  const TipoMantenimiento(this.api, this.label);
  final String api;
  final String label;

  static TipoMantenimiento desdeApi(String valor) =>
      values.firstWhere((t) => t.api == valor);
}

enum EstadoMantenimiento {
  abierto('ABIERTO', 'Abierto'),
  cerrado('CERRADO', 'Cerrado');

  const EstadoMantenimiento(this.api, this.label);
  final String api;
  final String label;

  static EstadoMantenimiento desdeApi(String valor) =>
      values.firstWhere((e) => e.api == valor);
}
