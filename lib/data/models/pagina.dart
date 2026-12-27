class Pagina<T> {
  const Pagina({
    required this.items,
    required this.total,
    required this.pagina,
    required this.limite,
    required this.totalPaginas,
  });

  final List<T> items;

  final int total;
  final int pagina;
  final int limite;
  final int totalPaginas;

  bool get hayMas => pagina < totalPaginas;

  factory Pagina.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) desdeJson,
  ) {
    final meta = json['meta'] as Map<String, dynamic>;
    return Pagina(
      items: [
        for (final j in json['data'] as List<dynamic>)
          desdeJson(j as Map<String, dynamic>),
      ],
      total: meta['total'] as int,
      pagina: meta['page'] as int,
      limite: meta['limit'] as int,
      totalPaginas: meta['totalPages'] as int,
    );
  }
}
