import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'license_api_service.dart';
import 'license_models.dart';
import 'license_storage.dart';
import 'device_id.dart';

/// Pantalla de activación de licencia para FULLTECH POS
class LicenseScreen extends StatefulWidget {
  /// Callback opcional cuando la licencia se activa exitosamente
  /// Devuelve la LicenseInfo activada
  final Function(LicenseInfo)? onLicenseActivated;

  const LicenseScreen({
    super.key,
    this.onLicenseActivated,
  });

  @override
  State<LicenseScreen> createState() => _LicenseScreenState();
}

class _LicenseScreenState extends State<LicenseScreen> {
  final _licenseKeyController = TextEditingController();
  final _licenseApiService = LicenseApiService();
  
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _licenseKeyController.dispose();
    super.dispose();
  }

  /// Activa la licencia
  Future<void> _activateLicense() async {
    final licenseKey = _licenseKeyController.text.trim().toUpperCase();

    if (licenseKey.isEmpty) {
      _showError('Por favor ingresa una clave de licencia');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      // Obtener o generar el ID del dispositivo
      final deviceId = await DeviceIdManager.getDeviceId();

      // Activar la licencia
      final licenseInfo = await _licenseApiService.activate(licenseKey, deviceId);

      // Guardar la licencia localmente
      await LicenseStorage.saveLicense(licenseInfo, deviceId);

      if (mounted) {
        setState(() {
          _isLoading = false;
          _successMessage =
              '¡Licencia activada exitosamente!\nTipo: ${licenseInfo.tipo}';
        });

        // Llamar al callback si existe
        widget.onLicenseActivated?.call(licenseInfo);

        // Mostrar mensaje de éxito brevemente antes de navegar
        await Future.delayed(const Duration(milliseconds: 500));
      }
    } on LicenseException catch (e) {
      if (mounted) {
        _showError(_getSpanishErrorMessage(e.code));
      }
    } catch (e) {
      if (mounted) {
        _showError('Error inesperado: ${e.toString()}');
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  /// Muestra un mensaje de error
  void _showError(String message) {
    setState(() {
      _errorMessage = message;
      _successMessage = null;
    });
  }

  /// Obtiene mensaje de error amigable en español según el código
  String _getSpanishErrorMessage(String code) {
    return switch (code) {
      'NOT_FOUND' =>
        'Licencia no encontrada. Verifica la clave o contáctanos.',
      'MAX_DEVICES_REACHED' =>
        'Esta licencia ya alcanzó el número máximo de equipos permitidos.',
      'BLOCKED_OR_EXPIRED' || 'BLOCKED' =>
        'Licencia bloqueada o vencida. Escríbenos para revisarla.',
      'ACTIVATION_NOT_FOUND' =>
        'La activación no existe. Verifica los datos e intenta nuevamente.',
      'TIMEOUT' => 'La solicitud tardó demasiado. Verifica tu conexión.',
      'NETWORK_ERROR' =>
        'Error de conexión. Verifica tu acceso a internet.',
      _ =>
        'Error al activar la licencia. Revisa tu conexión o intenta de nuevo.',
    };
  }

  /// Abre WhatsApp con el número predefinido
  Future<void> _openWhatsApp() async {
    const phoneNumber = '18295319442';
    const message =
        'Hola, necesito ayuda con la activación/licencia de FULLTECH POS.';
    final whatsappUrl = Uri.parse(
      'https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}',
    );

    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(
          whatsappUrl,
          mode: LaunchMode.externalApplication,
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se pudo abrir WhatsApp'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDarkMode ? Colors.grey[850] : Colors.white;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              primaryColor.withOpacity(0.1),
              primaryColor.withOpacity(0.05),
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Card(
                  elevation: 8,
                  color: cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo/Icono
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.lock_open,
                            size: 48,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Título
                        Text(
                          'Activar licencia de\nFULLTECH POS',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Subtítulo
                        Text(
                          'Ingresa tu clave de licencia para continuar',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Campo de entrada de licencia
                        TextField(
                          controller: _licenseKeyController,
                          enabled: !_isLoading,
                          textInputAction: TextInputAction.done,
                          onSubmitted: _isLoading ? null : (_) => _activateLicense(),
                          decoration: InputDecoration(
                            hintText: 'Ej: LIC-XXXX-XXXX-XXXX',
                            labelText: 'Clave de Licencia',
                            prefixIcon: Icon(
                              Icons.vpn_key,
                              color: primaryColor,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: primaryColor,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Mensaje de error
                        if (_errorMessage != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.3),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(
                                color: Colors.red[700],
                                fontSize: 13,
                              ),
                            ),
                          ),

                        // Mensaje de éxito
                        if (_successMessage != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              border: Border.all(
                                color: Colors.green.withOpacity(0.3),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _successMessage!,
                              style: TextStyle(
                                color: Colors.green[700],
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                        // Espaciador
                        if (_errorMessage != null || _successMessage != null)
                          const SizedBox(height: 16),

                        // Botón de activación
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _activateLicense,
                            icon: _isLoading
                                ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).primaryColorLight,
                                ),
                              ),
                            )
                                : const Icon(Icons.check_circle_outline),
                            label: Text(
                              _isLoading
                                  ? 'Activando licencia...'
                                  : 'Activar Licencia',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Botón de contacto WhatsApp
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: _isLoading ? null : _openWhatsApp,
                            icon: const Icon(Icons.message),
                            label: const Text(
                              'Contactar por WhatsApp',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Disclaimer
                        Text(
                          'La licencia se guardará en este equipo.\n'
                          'Necesitarás una conexión a internet para activar.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDarkMode
                                ? Colors.grey[500]
                                : Colors.grey[700],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
