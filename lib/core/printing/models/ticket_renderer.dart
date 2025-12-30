import 'package:intl/intl.dart';
import 'ticket_layout_config.dart';
import 'ticket_data.dart';
import 'company_info.dart';

/// Renderer centralizado que genera líneas de ticket
/// FUENTE ÚNICA DE VERDAD para el layout del ticket
///
/// Utilizado por:
/// - Vista previa del ticket (widget)
/// - Impresión térmica (texto plano)
/// - Generación de PDF (convierte líneas a PDF)
class TicketRenderer {
  final TicketLayoutConfig config;
  final CompanyInfo company;

  TicketRenderer({required this.config, required this.company});

  /// Genera el ticket como una lista de líneas de texto
  /// Estructura elegante y profesional según especificaciones
  /// Esta es la fuente única de verdad del layout.
  /// Todos los renderers (preview, PDF, thermal) usan esto.
  List<String> buildLines(TicketData data) {
    final lines = <String>[];
    final w = config.maxCharsPerLine;

    // ============================================================
    // 1. ENCABEZADO: EMPRESA (centrado)
    // ============================================================
    if (config.showCompanyInfo) {
      lines.add(alignText(company.name.toUpperCase(), w, 'center'));

      // RNC y Teléfono en la misma línea
      final rnc = company.rnc ?? '';
      final phone = company.primaryPhone ?? '';
      if (rnc.isNotEmpty || phone.isNotEmpty) {
        final rncPart = rnc.isNotEmpty ? 'RNC: $rnc' : '';
        final phonePart = phone.isNotEmpty ? 'Tel: $phone' : '';
        final separator = (rncPart.isNotEmpty && phonePart.isNotEmpty)
            ? ' | '
            : '';
        lines.add(alignText('$rncPart$separator$phonePart', w, 'center'));
      }

      if (company.address != null && company.address!.isNotEmpty) {
        final addressLines = company.address!.split('\n');
        for (final line in addressLines) {
          lines.add(alignText(line, w, 'center'));
        }
      }
      lines.add(sepLine(w));
      _addSectionSpace(lines, 1);
    }

    // ============================================================
    // 2. BANDA DECORATIVA: FACTURA/TIPO DE DOCUMENTO
    // ============================================================
    final docType = _getDocumentType(data.type);
    lines.add(alignText(docType, w, 'center'));
    lines.add(sepLine(w));
    _addSectionSpace(lines, 1);

    // ============================================================
    // 3. FILA CAJERO + FECHA/TICKET (dos columnas)
    // ============================================================
    if (config.showCashier && data.cashierName != null) {
      final cajeroLabel = 'Cajero: ${data.cashierName}';
      final dateStr = 'FECHA: ${_formatDate(data.dateTime)}';
      final ticketStr = 'TICKET: ${data.ticketNumber}';

      // Línea 1: Cajero a la izquierda, Fecha a la derecha
      final spaces1 = w - cajeroLabel.length - dateStr.length;
      final padding1 = spaces1 > 0 ? ' ' * spaces1 : ' ';
      lines.add(cajeroLabel + padding1 + dateStr);

      // Línea 2: Ticket a la derecha
      lines.add(alignText(ticketStr, w, 'right'));
    } else {
      // Si no hay cajero, solo mostrar Fecha y Ticket centrados
      final dateStr = 'FECHA: ${_formatDate(data.dateTime)}';
      lines.add(alignText(dateStr, w, 'center'));
      lines.add(alignText('TICKET: ${data.ticketNumber}', w, 'center'));
    }

    if (data.isCopy) {
      lines.add(alignText('*** COPIA ***', w, 'center'));
    }
    if (data.extraLegend != null) {
      lines.add(alignText(data.extraLegend!, w, 'center'));
    }

    // NCF si existe
    if (config.showNcf && data.ncf != null && data.ncf!.isNotEmpty) {
      lines.add(alignText('NCF: ${data.ncf}', w, 'left'));
    }

    lines.add(sepLine(w));
    _addSectionSpace(lines, 1);

    // ============================================================
    // 4. DATOS DEL CLIENTE (limpio, izquierda)
    // ============================================================
    if (config.showClientInfo && data.client != null) {
      lines.add('DATOS DEL CLIENTE:');
      lines.add('Nombre: ${data.client!.name}');
      if (data.client!.rnc != null && data.client!.rnc!.isNotEmpty) {
        lines.add('RNC/Cédula: ${data.client!.rnc}');
      }
      if (data.client!.phone != null && data.client!.phone!.isNotEmpty) {
        lines.add('Teléfono: ${data.client!.phone}');
      }
      lines.add(sepLine(w));
      _addSectionSpace(lines, 1);
    }

    // ============================================================
    // 5. DETALLE DE VENTAS: CANT | PRODUCTO | PRECIO (solo 3 columnas)
    // ============================================================
    // Dimensiones de columnas optimizadas para lectura
    final int cantWidth = 5; // CANT.
    final int priceWidth = 11; // PRECIO (alineado derecha)
    final int productWidth =
        w - cantWidth - priceWidth - 3; // Resto para PRODUCTO

    // Encabezado de tabla ENCERRADO
    lines.add(sepLine(w, '='));
    final cantHeader = alignText('CANT', cantWidth, 'left');
    final prodHeader = alignText('PRODUCTO', productWidth, 'left');
    final priceHeader = alignText('PRECIO', priceWidth, 'right');
    lines.add('$cantHeader $prodHeader $priceHeader');
    lines.add(sepLine(w, '='));

    // Filas de productos
    for (final item in data.items) {
      final cant = alignText(
        item.quantity.toStringAsFixed(0),
        cantWidth,
        'right',
      );
      final prod = alignText(item.name, productWidth, 'left');
      final price = alignText(
        'RD\$ ${_formatNumber(item.unitPrice)}',
        priceWidth,
        'right',
      );
      lines.add('$cant $prod $price');
    }

    lines.add(sepLine(w));
    _addSectionSpace(lines, 1);

    // ============================================================
    // 6. TOTALES (alineados a la derecha)
    // ============================================================
    if (config.showTotalsBreakdown) {
      lines.add(
        totalsLine('SUB-TOTAL', 'RD\$ ${_formatNumber(data.subtotal)}', w),
      );

      if (data.discount > 0) {
        lines.add(
          totalsLine('DESCUENTO', 'RD\$ ${_formatNumber(data.discount)}', w),
        );
      }

      if (config.showItbis && data.itbis > 0) {
        final itbisPercent = (data.itbisRate * 100).toStringAsFixed(0);
        lines.add(
          totalsLine(
            'ITBIS ($itbisPercent%)',
            'RD\$ ${_formatNumber(data.itbis)}',
            w,
          ),
        );
      }

      lines.add(sepLine(w));
    }

    // TOTAL (siempre visible, prominente)
    lines.add(totalsLine('TOTAL', 'RD\$ ${_formatNumber(data.total)}', w));
    _addSectionSpace(lines, 1);

    // ============================================================
    // 7. FORMA DE PAGO (si está configurada)
    // ============================================================
    if (config.showPaymentInfo && data.paymentMethod.isNotEmpty) {
      lines.add(sepLine(w));
      lines.add(alignText('Pago: ${data.paymentMethod}', w, 'center'));

      if (data.paidAmount > 0) {
        lines.add(
          totalsLine('Recibido', 'RD\$ ${_formatNumber(data.paidAmount)}', w),
        );
      }

      if (data.changeAmount > 0) {
        lines.add(
          totalsLine('Cambio', 'RD\$ ${_formatNumber(data.changeAmount)}', w),
        );
      }
      _addSectionSpace(lines, 1);
    }

    // ============================================================
    // 8. FOOTER (centrado, profesional)
    // ============================================================
    lines.add(alignText('Gracias por su compra', w, 'center'));
    lines.add(alignText('No se aceptan devoluciones sin', w, 'center'));
    lines.add(alignText('presentar este ticket.', w, 'center'));

    if (config.showFooterMessage && config.footerMessage.isNotEmpty) {
      _addSectionSpace(lines, 1);
      lines.add(alignText(config.footerMessage, w, 'center'));
    }

    // Espacio para corte (ESC/POS)
    if (config.autoCut) {
      _addSectionSpace(lines, 3);
    }

    return lines;
  }

  // ============================================================
  // HELPERS
  // ============================================================

  /// Alinea texto genéricamente respetando maxCharsPerLine
  String alignText(String text, int width, String align) {
    if (text.length > width) {
      text = text.substring(0, width);
    }
    switch (align) {
      case 'right':
        return text.padLeft(width);
      case 'center':
        final left = ((width - text.length) / 2).floor();
        final right = width - text.length - left;
        return ' ' * left + text + ' ' * right;
      case 'left':
      default:
        return text.padRight(width);
    }
  }

  /// Crea una línea separadora del ancho especificado
  String sepLine(int width, [String char = '-']) {
    return List.filled(width, char).join('');
  }

  /// Alinea un total (label: value) alineado a la derecha
  String totalsLine(String label, String value, int width) {
    final text = '$label: $value';
    return alignText(text, width, 'right');
  }

  void _addSectionSpace(List<String> lines, [int count = 1]) {
    for (int i = 0; i < count; i++) {
      lines.add('');
    }
  }

  String _getDocumentType(TicketType type) {
    switch (type) {
      case TicketType.sale:
        return 'FACTURA';
      case TicketType.quote:
        return 'COTIZACIÓN';
      case TicketType.refund:
        return 'DEVOLUCIÓN';
      case TicketType.credit:
        return 'NOTA DE CRÉDITO';
      case TicketType.copy:
        return 'COPIA';
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String _formatNumber(double value) {
    return value.toStringAsFixed(2).replaceAll('.', ',');
  }
}
