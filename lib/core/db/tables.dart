/// Nombres de tablas de la base de datos
class DbTables {
  DbTables._();

  static const String appConfig = 'app_config';
  static const String clients = 'clients';
  static const String categories = 'categories';
  static const String suppliers = 'suppliers';
  static const String products = 'products';
  static const String stockMovements = 'stock_movements';

  // Compras / Órdenes de compra
  static const String purchaseOrders = 'compras_ordenes';
  static const String purchaseOrderItems = 'compras_detalle';
  
  // Ventas
  static const String sales = 'sales';
  static const String saleItems = 'sale_items';
  static const String returns = 'returns';
  
  // Configuración de negocio y fiscal
  static const String businessInfo = 'business_info';
  static const String appSettings = 'app_settings';
  static const String ncfBooks = 'ncf_books';
  static const String customersNcfUsage = 'customers_ncf_usage';
  
  // Usuarios y caja
  static const String users = 'users';
  static const String cashSessions = 'cash_sessions';
  static const String cashMovements = 'cash_movements';
  
  // Préstamos
  static const String loans = 'loans';
  static const String loanCollaterals = 'loan_collaterals';
  static const String loanInstallments = 'loan_installments';
  static const String loanPayments = 'loan_payments';
  
  // Tickets POS y Cotizaciones
  static const String posTickets = 'pos_tickets';
  static const String posTicketItems = 'pos_ticket_items';
  static const String quotes = 'quotes';
  static const String quoteItems = 'quote_items';
  
  // Configuración de impresora y créditos
  static const String printerSettings = 'printer_settings';
  static const String creditPayments = 'credit_payments';
  static const String returnItems = 'return_items';
  
  // Futuros módulos
  static const String pawn = 'pawn';
  static const String services = 'services';
}
