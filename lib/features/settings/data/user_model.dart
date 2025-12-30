/// Modelo de usuario del sistema
class UserModel {
  final int? id;
  final String username;
  final String? displayName;
  final String? pin;
  final String? passwordHash;
  final String role; // 'admin' o 'cashier'
  final int isActive;
  final String? permissions; // JSON string con permisos personalizados
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;

  UserModel({
    this.id,
    required this.username,
    this.displayName,
    this.pin,
    this.passwordHash,
    this.role = 'cashier',
    this.isActive = 1,
    this.permissions,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
  });

  bool get isAdmin => role == 'admin';
  bool get isCashier => role == 'cashier';
  bool get isActiveUser => isActive == 1;
  bool get hasPassword => passwordHash != null && passwordHash!.isNotEmpty;

  String get roleLabel => isAdmin ? 'Administrador' : 'Cajero';
  String get displayLabel => displayName ?? username;

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'username': username,
    'display_name': displayName,
    'pin': pin,
    'password_hash': passwordHash,
    'role': role,
    'is_active': isActive,
    'permissions': permissions,
    'created_at_ms': createdAtMs,
    'updated_at_ms': updatedAtMs,
    'deleted_at_ms': deletedAtMs,
  };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    id: map['id'] as int?,
    username: map['username'] as String,
    displayName: map['display_name'] as String?,
    pin: map['pin'] as String?,
    passwordHash: map['password_hash'] as String?,
    role: map['role'] as String? ?? 'cashier',
    isActive: map['is_active'] as int? ?? 1,
    permissions: map['permissions'] as String?,
    createdAtMs: map['created_at_ms'] as int,
    updatedAtMs: map['updated_at_ms'] as int,
    deletedAtMs: map['deleted_at_ms'] as int?,
  );

  UserModel copyWith({
    int? id,
    String? username,
    String? displayName,
    String? pin,
    String? passwordHash,
    String? role,
    int? isActive,
    String? permissions,
    int? createdAtMs,
    int? updatedAtMs,
    int? deletedAtMs,
  }) => UserModel(
    id: id ?? this.id,
    username: username ?? this.username,
    displayName: displayName ?? this.displayName,
    pin: pin ?? this.pin,
    passwordHash: passwordHash ?? this.passwordHash,
    role: role ?? this.role,
    isActive: isActive ?? this.isActive,
    permissions: permissions ?? this.permissions,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs ?? this.deletedAtMs,
  );
}

/// Modelo de permisos del sistema
class UserPermissions {
  // Ventas
  final bool canSell;
  final bool canVoidSale;
  final bool canApplyDiscount;
  final bool canViewSalesHistory;
  
  // Productos
  final bool canViewProducts;
  final bool canEditProducts;
  final bool canDeleteProducts;
  final bool canAdjustStock;
  
  // Clientes
  final bool canViewClients;
  final bool canEditClients;
  final bool canDeleteClients;
  
  // Caja
  final bool canOpenCash;
  final bool canCloseCash;
  final bool canViewCashHistory;
  final bool canMakeCashMovements;
  
  // Reportes
  final bool canViewReports;
  final bool canExportReports;
  
  // Cotizaciones
  final bool canCreateQuotes;
  final bool canViewQuotes;
  
  // Préstamos/Empeños
  final bool canViewLoans;
  final bool canCreateLoans;
  final bool canEditLoans;
  
  // Herramientas
  final bool canAccessTools;
  
  // Devoluciones
  final bool canProcessReturns;
  
  // Créditos
  final bool canViewCredits;
  final bool canManageCredits;
  
  // Usuarios (solo admin normalmente)
  final bool canManageUsers;
  
  // Configuración
  final bool canAccessSettings;

  const UserPermissions({
    this.canSell = true,
    this.canVoidSale = false,
    this.canApplyDiscount = true,
    this.canViewSalesHistory = true,
    this.canViewProducts = true,
    this.canEditProducts = false,
    this.canDeleteProducts = false,
    this.canAdjustStock = false,
    this.canViewClients = true,
    this.canEditClients = true,
    this.canDeleteClients = false,
    this.canOpenCash = true,
    this.canCloseCash = true,
    this.canViewCashHistory = false,
    this.canMakeCashMovements = false,
    this.canViewReports = false,
    this.canExportReports = false,
    this.canCreateQuotes = true,
    this.canViewQuotes = true,
    this.canViewLoans = false,
    this.canCreateLoans = false,
    this.canEditLoans = false,
    this.canAccessTools = false,
    this.canProcessReturns = false,
    this.canViewCredits = true,
    this.canManageCredits = false,
    this.canManageUsers = false,
    this.canAccessSettings = false,
  });

  /// Permisos completos para admin
  factory UserPermissions.admin() => const UserPermissions(
    canSell: true,
    canVoidSale: true,
    canApplyDiscount: true,
    canViewSalesHistory: true,
    canViewProducts: true,
    canEditProducts: true,
    canDeleteProducts: true,
    canAdjustStock: true,
    canViewClients: true,
    canEditClients: true,
    canDeleteClients: true,
    canOpenCash: true,
    canCloseCash: true,
    canViewCashHistory: true,
    canMakeCashMovements: true,
    canViewReports: true,
    canExportReports: true,
    canCreateQuotes: true,
    canViewQuotes: true,
    canViewLoans: true,
    canCreateLoans: true,
    canEditLoans: true,
    canAccessTools: true,
    canProcessReturns: true,
    canViewCredits: true,
    canManageCredits: true,
    canManageUsers: true,
    canAccessSettings: true,
  );

  /// Permisos básicos para cajero
  factory UserPermissions.cashier() => const UserPermissions(
    canSell: true,
    canVoidSale: false,
    canApplyDiscount: true,
    canViewSalesHistory: true,
    canViewProducts: true,
    canEditProducts: false,
    canDeleteProducts: false,
    canAdjustStock: false,
    canViewClients: true,
    canEditClients: true,
    canDeleteClients: false,
    canOpenCash: true,
    canCloseCash: true,
    canViewCashHistory: false,
    canMakeCashMovements: false,
    canViewReports: false,
    canExportReports: false,
    canCreateQuotes: true,
    canViewQuotes: true,
    canViewLoans: false,
    canCreateLoans: false,
    canEditLoans: false,
    canAccessTools: false,
    canProcessReturns: false,
    canViewCredits: true,
    canManageCredits: false,
    canManageUsers: false,
    canAccessSettings: false,
  );

  Map<String, dynamic> toMap() => {
    'can_sell': canSell,
    'can_void_sale': canVoidSale,
    'can_apply_discount': canApplyDiscount,
    'can_view_sales_history': canViewSalesHistory,
    'can_view_products': canViewProducts,
    'can_edit_products': canEditProducts,
    'can_delete_products': canDeleteProducts,
    'can_adjust_stock': canAdjustStock,
    'can_view_clients': canViewClients,
    'can_edit_clients': canEditClients,
    'can_delete_clients': canDeleteClients,
    'can_open_cash': canOpenCash,
    'can_close_cash': canCloseCash,
    'can_view_cash_history': canViewCashHistory,
    'can_make_cash_movements': canMakeCashMovements,
    'can_view_reports': canViewReports,
    'can_export_reports': canExportReports,
    'can_create_quotes': canCreateQuotes,
    'can_view_quotes': canViewQuotes,
    'can_view_loans': canViewLoans,
    'can_create_loans': canCreateLoans,
    'can_edit_loans': canEditLoans,
    'can_access_tools': canAccessTools,
    'can_process_returns': canProcessReturns,
    'can_view_credits': canViewCredits,
    'can_manage_credits': canManageCredits,
    'can_manage_users': canManageUsers,
    'can_access_settings': canAccessSettings,
  };

  factory UserPermissions.fromMap(Map<String, dynamic> map) => UserPermissions(
    canSell: map['can_sell'] as bool? ?? true,
    canVoidSale: map['can_void_sale'] as bool? ?? false,
    canApplyDiscount: map['can_apply_discount'] as bool? ?? true,
    canViewSalesHistory: map['can_view_sales_history'] as bool? ?? true,
    canViewProducts: map['can_view_products'] as bool? ?? true,
    canEditProducts: map['can_edit_products'] as bool? ?? false,
    canDeleteProducts: map['can_delete_products'] as bool? ?? false,
    canAdjustStock: map['can_adjust_stock'] as bool? ?? false,
    canViewClients: map['can_view_clients'] as bool? ?? true,
    canEditClients: map['can_edit_clients'] as bool? ?? true,
    canDeleteClients: map['can_delete_clients'] as bool? ?? false,
    canOpenCash: map['can_open_cash'] as bool? ?? true,
    canCloseCash: map['can_close_cash'] as bool? ?? true,
    canViewCashHistory: map['can_view_cash_history'] as bool? ?? false,
    canMakeCashMovements: map['can_make_cash_movements'] as bool? ?? false,
    canViewReports: map['can_view_reports'] as bool? ?? false,
    canExportReports: map['can_export_reports'] as bool? ?? false,
    canCreateQuotes: map['can_create_quotes'] as bool? ?? true,
    canViewQuotes: map['can_view_quotes'] as bool? ?? true,
    canViewLoans: map['can_view_loans'] as bool? ?? false,
    canCreateLoans: map['can_create_loans'] as bool? ?? false,
    canEditLoans: map['can_edit_loans'] as bool? ?? false,
    canAccessTools: map['can_access_tools'] as bool? ?? false,
    canProcessReturns: map['can_process_returns'] as bool? ?? false,
    canViewCredits: map['can_view_credits'] as bool? ?? true,
    canManageCredits: map['can_manage_credits'] as bool? ?? false,
    canManageUsers: map['can_manage_users'] as bool? ?? false,
    canAccessSettings: map['can_access_settings'] as bool? ?? false,
  );

  UserPermissions copyWith({
    bool? canSell,
    bool? canVoidSale,
    bool? canApplyDiscount,
    bool? canViewSalesHistory,
    bool? canViewProducts,
    bool? canEditProducts,
    bool? canDeleteProducts,
    bool? canAdjustStock,
    bool? canViewClients,
    bool? canEditClients,
    bool? canDeleteClients,
    bool? canOpenCash,
    bool? canCloseCash,
    bool? canViewCashHistory,
    bool? canMakeCashMovements,
    bool? canViewReports,
    bool? canExportReports,
    bool? canCreateQuotes,
    bool? canViewQuotes,
    bool? canViewLoans,
    bool? canCreateLoans,
    bool? canEditLoans,
    bool? canAccessTools,
    bool? canProcessReturns,
    bool? canViewCredits,
    bool? canManageCredits,
    bool? canManageUsers,
    bool? canAccessSettings,
  }) => UserPermissions(
    canSell: canSell ?? this.canSell,
    canVoidSale: canVoidSale ?? this.canVoidSale,
    canApplyDiscount: canApplyDiscount ?? this.canApplyDiscount,
    canViewSalesHistory: canViewSalesHistory ?? this.canViewSalesHistory,
    canViewProducts: canViewProducts ?? this.canViewProducts,
    canEditProducts: canEditProducts ?? this.canEditProducts,
    canDeleteProducts: canDeleteProducts ?? this.canDeleteProducts,
    canAdjustStock: canAdjustStock ?? this.canAdjustStock,
    canViewClients: canViewClients ?? this.canViewClients,
    canEditClients: canEditClients ?? this.canEditClients,
    canDeleteClients: canDeleteClients ?? this.canDeleteClients,
    canOpenCash: canOpenCash ?? this.canOpenCash,
    canCloseCash: canCloseCash ?? this.canCloseCash,
    canViewCashHistory: canViewCashHistory ?? this.canViewCashHistory,
    canMakeCashMovements: canMakeCashMovements ?? this.canMakeCashMovements,
    canViewReports: canViewReports ?? this.canViewReports,
    canExportReports: canExportReports ?? this.canExportReports,
    canCreateQuotes: canCreateQuotes ?? this.canCreateQuotes,
    canViewQuotes: canViewQuotes ?? this.canViewQuotes,
    canViewLoans: canViewLoans ?? this.canViewLoans,
    canCreateLoans: canCreateLoans ?? this.canCreateLoans,
    canEditLoans: canEditLoans ?? this.canEditLoans,
    canAccessTools: canAccessTools ?? this.canAccessTools,
    canProcessReturns: canProcessReturns ?? this.canProcessReturns,
    canViewCredits: canViewCredits ?? this.canViewCredits,
    canManageCredits: canManageCredits ?? this.canManageCredits,
    canManageUsers: canManageUsers ?? this.canManageUsers,
    canAccessSettings: canAccessSettings ?? this.canAccessSettings,
  );
}
