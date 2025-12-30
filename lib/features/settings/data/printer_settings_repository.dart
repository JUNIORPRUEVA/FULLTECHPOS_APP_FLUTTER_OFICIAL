import '../../../core/db/app_db.dart';
import '../../../core/db/tables.dart';
import 'printer_settings_model.dart';

class PrinterSettingsRepository {
  PrinterSettingsRepository._();

  /// Obtiene la configuración actual de impresora
  static Future<PrinterSettingsModel?> getSettings() async {
    final db = await AppDb.database;

    final result = await db.query(DbTables.printerSettings);

    if (result.isEmpty) return null;
    return PrinterSettingsModel.fromMap(result.first);
  }

  /// Obtiene la configuración o crea una por defecto (plantilla profesional)
  static Future<PrinterSettingsModel> getOrCreate() async {
    final existing = await getSettings();
    if (existing != null) return existing;

    // Crear configuración por defecto con plantilla profesional
    final now = DateTime.now().millisecondsSinceEpoch;
    final defaultSettings = {
      'selected_printer_name': null,
      'paper_width_mm': 80,
      'chars_per_line': 48,
      'auto_print_on_payment': 0,
      'copies': 1,
      'show_itbis': 1,
      'show_ncf': 1,
      'show_cashier': 1,
      'show_client': 1,
      'show_payment_method': 1,
      'show_discounts': 1,
      'show_code': 1,
      'show_datetime': 1,
      'header_business_name': 'MI NEGOCIO',
      'header_rnc': '',
      'header_address': '',
      'header_phone': '',
      'header_extra': '',
      'footer_message': '¡Gracias por su preferencia!',
      'left_margin': 0,
      'right_margin': 0,
      'auto_cut': 1,
      'itbis_rate': 0.18,
      'created_at_ms': now,
      'updated_at_ms': now,
      // Nuevos campos - plantilla profesional
      'font_family': 'arialBlack',
      'font_size': 'normal',
      'show_logo': 1,
      'logo_size': 60,
      'show_business_data': 1,
      'show_subtotal_itbis_total': 1,
      'auto_height': 1,
      'top_margin': 8,
      'bottom_margin': 8,
      'font_size_level': 5,
      'line_spacing_level': 5,
      'section_spacing_level': 5,
    };

    final db = await AppDb.database;
    await db.insert(DbTables.printerSettings, defaultSettings);

    return PrinterSettingsModel.fromMap({...defaultSettings, 'id': 1});
  }

  /// Actualiza la configuración de impresora
  static Future<void> updateSettings(PrinterSettingsModel settings) async {
    final db = await AppDb.database;

    final now = DateTime.now().millisecondsSinceEpoch;
    final settingsToUpdate = settings.copyWith(updatedAtMs: now);
    final map = settingsToUpdate.toMap();
    map.remove('id');

    await db.update(
      DbTables.printerSettings,
      map,
      where: 'id = ?',
      whereArgs: [settings.id ?? 1],
    );
  }

  /// Restablece configuración a valores por defecto (mantiene la impresora seleccionada)
  static Future<PrinterSettingsModel> resetToDefaults() async {
    final db = await AppDb.database;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Obtener la impresora actual para mantenerla
    final currentSettings = await getSettings();
    final currentPrinter = currentSettings?.selectedPrinterName;

    final defaults = {
      'selected_printer_name': currentPrinter, // Mantener impresora actual
      'paper_width_mm': 80,
      'chars_per_line': 48,
      'auto_print_on_payment': 0,
      'copies': 1,
      'show_itbis': 1,
      'show_ncf': 1,
      'show_cashier': 1,
      'show_client': 1,
      'show_payment_method': 1,
      'show_discounts': 1,
      'show_code': 1,
      'show_datetime': 1,
      'header_business_name': 'MI NEGOCIO',
      'header_rnc': '',
      'header_address': '',
      'header_phone': '',
      'header_extra': '',
      'footer_message': 'Gracias por su compra',
      'left_margin': 0,
      'right_margin': 0,
      'auto_cut': 1,
      'itbis_rate': 0.18,
      'updated_at_ms': now,
      // Nuevos campos
      'font_family': 'arialBlack',
      'font_size': 'normal',
      'show_logo': 1,
      'logo_size': 60,
      'show_business_data': 1,
      'show_subtotal_itbis_total': 1,
      'auto_height': 1,
      'top_margin': 8,
      'bottom_margin': 8,
      'font_size_level': 5,
      'line_spacing_level': 5,
      'section_spacing_level': 5,
    };

    await db.update(
      DbTables.printerSettings,
      defaults,
      where: 'id = ?',
      whereArgs: [1],
    );

    return getOrCreate();
  }

  /// Restaura la plantilla profesional ejecutiva (mantiene la impresora seleccionada)
  static Future<PrinterSettingsModel> resetToProfessional() async {
    final db = await AppDb.database;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Obtener la impresora actual para mantenerla
    final currentSettings = await getSettings();
    final currentPrinter = currentSettings?.selectedPrinterName;

    final professional = {
      'selected_printer_name': currentPrinter, // Mantener impresora actual
      'paper_width_mm': 80,
      'chars_per_line': 48,
      'auto_print_on_payment': 1, // Activar auto-impresión
      'copies': 1,
      'show_itbis': 1,
      'show_ncf': 1,
      'show_cashier': 1,
      'show_client': 1,
      'show_payment_method': 1,
      'show_discounts': 1,
      'show_code': 1,
      'show_datetime': 1,
      'header_business_name': currentSettings?.headerBusinessName ?? 'MI NEGOCIO',
      'header_rnc': currentSettings?.headerRnc ?? '',
      'header_address': currentSettings?.headerAddress ?? '',
      'header_phone': currentSettings?.headerPhone ?? '',
      'header_extra': currentSettings?.headerExtra ?? '',
      'footer_message': '¡Gracias por su preferencia!',
      'left_margin': 0,
      'right_margin': 0,
      'auto_cut': 1,
      'itbis_rate': 0.18,
      'updated_at_ms': now,
      // Estilo profesional ejecutivo
      'font_family': 'arialBlack',
      'font_size': 'normal',
      'show_logo': 1,
      'logo_size': 70,
      'show_business_data': 1,
      'show_subtotal_itbis_total': 1,
      'auto_height': 1,
      'top_margin': 10,
      'bottom_margin': 10,
      'font_size_level': 5,
      'line_spacing_level': 5,
      'section_spacing_level': 5,
    };

    await db.update(
      DbTables.printerSettings,
      professional,
      where: 'id = ?',
      whereArgs: [1],
    );

    return getOrCreate();
  }
}
