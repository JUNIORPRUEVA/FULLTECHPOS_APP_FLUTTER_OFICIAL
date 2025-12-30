import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../data/client_model.dart';
import '../data/clients_repository.dart';
import '../utils/phone_validator.dart';

/// Diálogo de formulario para crear/editar clientes
class ClientFormDialog extends StatefulWidget {
  final ClientModel? client;

  const ClientFormDialog({super.key, this.client});

  @override
  State<ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends State<ClientFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _direccionController = TextEditingController();
  final _rncController = TextEditingController();
  final _cedulaController = TextEditingController();

  bool _isActive = true;
  bool _hasCredit = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.client != null) {
      _nombreController.text = widget.client!.nombre;
      _telefonoController.text = widget.client!.telefono ?? '';
      _direccionController.text = widget.client!.direccion ?? '';
      _rncController.text = widget.client!.rnc ?? '';
      _cedulaController.text = widget.client!.cedula ?? '';
      _isActive = widget.client!.isActive;
      _hasCredit = widget.client!.hasCredit;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    _direccionController.dispose();
    _rncController.dispose();
    _cedulaController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final now = DateTime.now().millisecondsSinceEpoch;

      final client = ClientModel(
        id: widget.client?.id,
        nombre: _nombreController.text.trim(),
        telefono: _telefonoController.text.trim().isEmpty
            ? null
            : _telefonoController.text.trim(),
        direccion: _direccionController.text.trim().isEmpty
            ? null
            : _direccionController.text.trim(),
        rnc: _rncController.text.trim().isEmpty
            ? null
            : _rncController.text.trim(),
        cedula: _cedulaController.text.trim().isEmpty
            ? null
            : _cedulaController.text.trim(),
        isActive: _isActive,
        hasCredit: _hasCredit,
        createdAtMs: widget.client?.createdAtMs ?? now,
        updatedAtMs: now,
      );

      if (widget.client == null) {
        // Crear nuevo cliente
        final clientId = await ClientsRepository.create(client);

        // Obtener el cliente creado para devolverlo
        final createdClient = await ClientsRepository.getById(clientId);

        if (mounted && createdClient != null) {
          Navigator.of(context).pop(createdClient);
        }
      } else {
        // Actualizar cliente existente
        await ClientsRepository.update(client);

        if (mounted) {
          // Devolver el cliente actualizado
          Navigator.of(context).pop(client);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.client != null;

    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingXL),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título
                  Row(
                    children: [
                      Icon(
                        isEditing ? Icons.edit : Icons.person_add,
                        color: AppColors.gold,
                        size: 28,
                      ),
                      const SizedBox(width: AppSizes.spaceM),
                      Text(
                        isEditing ? 'Editar Cliente' : 'Nuevo Cliente',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.spaceXL),

                  // Nombre (requerido)
                  TextFormField(
                    controller: _nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre *',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El nombre es obligatorio';
                      }
                      return null;
                    },
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: AppSizes.spaceM),

                  // Teléfono (requerido)
                  TextFormField(
                    controller: _telefonoController,
                    decoration: InputDecoration(
                      labelText: 'Teléfono *',
                      hintText: '(809) 555-1234 o 809-555-1234',
                      helperText: 'Formato RD: +1 (cód. área) XXX-XXXX',
                      prefixIcon: const Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El teléfono es obligatorio';
                      }

                      // Validar formato
                      if (!PhoneValidator.isValidRDPhone(value.trim())) {
                        return 'Formato inválido. Use un número RD: 809-555-1234';
                      }

                      return null;
                    },
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: AppSizes.spaceM),

                  // Dirección
                  TextFormField(
                    controller: _direccionController,
                    decoration: const InputDecoration(
                      labelText: 'Dirección',
                      prefixIcon: Icon(Icons.location_on),
                    ),
                    maxLines: 2,
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: AppSizes.spaceM),

                  // RNC
                  TextFormField(
                    controller: _rncController,
                    decoration: const InputDecoration(
                      labelText: 'RNC',
                      prefixIcon: Icon(Icons.business),
                    ),
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: AppSizes.spaceM),

                  // Cédula
                  TextFormField(
                    controller: _cedulaController,
                    decoration: const InputDecoration(
                      labelText: 'Cédula',
                      prefixIcon: Icon(Icons.badge),
                    ),
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: AppSizes.spaceL),

                  // Switches
                  Card(
                    color: AppColors.surfaceVariant,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.paddingM),
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: const Text('Cliente Activo'),
                            subtitle: Text(
                              _isActive
                                  ? 'El cliente puede realizar operaciones'
                                  : 'El cliente está desactivado',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            value: _isActive,
                            onChanged: _isLoading
                                ? null
                                : (value) => setState(() => _isActive = value),
                            activeColor: AppColors.teal500,
                            secondary: Icon(
                              _isActive ? Icons.check_circle : Icons.cancel,
                              color: _isActive
                                  ? AppColors.success
                                  : AppColors.textMuted,
                            ),
                          ),
                          const Divider(),
                          SwitchListTile(
                            title: const Text('Tiene Crédito'),
                            subtitle: Text(
                              _hasCredit
                                  ? 'El cliente tiene crédito con la empresa'
                                  : 'Sin crédito',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            value: _hasCredit,
                            onChanged: _isLoading
                                ? null
                                : (value) => setState(() => _hasCredit = value),
                            activeColor: AppColors.gold,
                            secondary: Icon(
                              _hasCredit
                                  ? Icons.credit_card
                                  : Icons.credit_card_off,
                              color: _hasCredit
                                  ? AppColors.gold
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceXL),

                  // Botones
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _isLoading
                            ? null
                            : () => Navigator.of(context).pop(null),
                        child: const Text('Cancelar'),
                      ),
                      const SizedBox(width: AppSizes.spaceM),
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _handleSave,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.bgDark,
                                ),
                              )
                            : const Icon(Icons.save),
                        label: Text(_isLoading ? 'Guardando...' : 'Guardar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.bgDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
