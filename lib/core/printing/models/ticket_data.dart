/// Modelo de datos para un ticket
/// Representa cualquier tipo de ticket (venta, cotización, devolución, etc.)
class TicketData {
  /// Número/código del ticket
  final String ticketNumber;

  /// Fecha y hora
  final DateTime dateTime;

  /// Nombre del cajero
  final String? cashierName;

  /// Información del cliente
  final ClientInfo? client;

  /// Items del ticket
  final List<TicketItemData> items;

  /// Subtotal antes de impuestos
  final double subtotal;

  /// Monto de descuento
  final double discount;

  /// Monto de ITBIS
  final double itbis;

  /// Porcentaje de ITBIS (0.18 = 18%)
  final double itbisRate;

  /// Total final
  final double total;

  /// Método de pago
  final String paymentMethod;

  /// Monto pagado
  final double paidAmount;

  /// Cambio/vuelto
  final double changeAmount;

  /// NCF (Número de Comprobante Fiscal)
  final String? ncf;

  /// Es una copia/reimpresión
  final bool isCopy;

  /// Leyenda extra (ej: "DEVOLUCIÓN", "CRÉDITO")
  final String? extraLegend;

  /// Tipo de documento
  final TicketType type;

  const TicketData({
    required this.ticketNumber,
    required this.dateTime,
    this.cashierName,
    this.client,
    required this.items,
    required this.subtotal,
    this.discount = 0,
    required this.itbis,
    this.itbisRate = 0.18,
    required this.total,
    required this.paymentMethod,
    this.paidAmount = 0,
    this.changeAmount = 0,
    this.ncf,
    this.isCopy = false,
    this.extraLegend,
    this.type = TicketType.sale,
  });

  /// Crear ticket de demostración
  factory TicketData.demo() {
    return TicketData(
      ticketNumber: 'DEMO-001',
      dateTime: DateTime.now(),
      cashierName: 'Cajero Demo',
      client: const ClientInfo(name: 'Cliente Demo', phone: '(809) 555-1234'),
      items: [
        const TicketItemData(
          name: 'Producto de Prueba',
          code: 'PROD-001',
          quantity: 2,
          unitPrice: 500.0,
          total: 1000.0,
        ),
      ],
      subtotal: 1000.0,
      itbis: 180.0,
      itbisRate: 0.18,
      total: 1180.0,
      paymentMethod: 'Efectivo',
      paidAmount: 1200.0,
      changeAmount: 20.0,
    );
  }

  /// Crear desde venta (SaleModel)
  factory TicketData.fromSale({
    required String localCode,
    required int createdAtMs,
    required double subtotal,
    required double total,
    required double itbisAmount,
    required double itbisRate,
    required String? paymentMethod,
    required double paidAmount,
    required double changeAmount,
    required double discountTotal,
    String? ncfFull,
    String? customerName,
    String? customerPhone,
    String? cashierName,
    required List<TicketItemData> items,
    bool isCopy = false,
  }) {
    return TicketData(
      ticketNumber: localCode,
      dateTime: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
      cashierName: cashierName,
      client: customerName != null
          ? ClientInfo(name: customerName, phone: customerPhone)
          : null,
      items: items,
      subtotal: subtotal,
      discount: discountTotal,
      itbis: itbisAmount,
      itbisRate: itbisRate,
      total: total,
      paymentMethod: _translatePaymentMethod(paymentMethod ?? 'cash'),
      paidAmount: paidAmount,
      changeAmount: changeAmount,
      ncf: ncfFull,
      isCopy: isCopy,
      type: TicketType.sale,
    );
  }

  static String _translatePaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'Efectivo';
      case 'card':
        return 'Tarjeta';
      case 'transfer':
        return 'Transferencia';
      case 'mixed':
        return 'Mixto';
      case 'credit':
        return 'Crédito';
      default:
        return method;
    }
  }

  TicketData copyWith({
    String? ticketNumber,
    DateTime? dateTime,
    String? cashierName,
    ClientInfo? client,
    List<TicketItemData>? items,
    double? subtotal,
    double? discount,
    double? itbis,
    double? itbisRate,
    double? total,
    String? paymentMethod,
    double? paidAmount,
    double? changeAmount,
    String? ncf,
    bool? isCopy,
    String? extraLegend,
    TicketType? type,
  }) {
    return TicketData(
      ticketNumber: ticketNumber ?? this.ticketNumber,
      dateTime: dateTime ?? this.dateTime,
      cashierName: cashierName ?? this.cashierName,
      client: client ?? this.client,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      itbis: itbis ?? this.itbis,
      itbisRate: itbisRate ?? this.itbisRate,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paidAmount: paidAmount ?? this.paidAmount,
      changeAmount: changeAmount ?? this.changeAmount,
      ncf: ncf ?? this.ncf,
      isCopy: isCopy ?? this.isCopy,
      extraLegend: extraLegend ?? this.extraLegend,
      type: type ?? this.type,
    );
  }
}

/// Tipo de ticket
enum TicketType {
  sale, // Venta normal
  quote, // Cotización
  refund, // Devolución
  credit, // Nota de crédito
  copy, // Copia/Reimpresión
}

/// Información del cliente en ticket
class ClientInfo {
  final String name;
  final String? phone;
  final String? rnc;
  final String? email;
  final String? address;

  const ClientInfo({
    required this.name,
    this.phone,
    this.rnc,
    this.email,
    this.address,
  });
}

/// Item de un ticket
class TicketItemData {
  final String name;
  final String? code;
  final double quantity;
  final double unitPrice;
  final double total;
  final double? discount;

  const TicketItemData({
    required this.name,
    this.code,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    this.discount,
  });

  /// Crear desde item de venta
  factory TicketItemData.fromSaleItem({
    required String productName,
    String? productCode,
    required double qty,
    required double unitPrice,
    required double totalLine,
  }) {
    return TicketItemData(
      name: productName,
      code: productCode,
      quantity: qty,
      unitPrice: unitPrice,
      total: totalLine,
    );
  }
}
