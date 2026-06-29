import 'package:flutter/material.dart';
import 'package:panaderia_nicol_pos/Services/Login_service.dart';
import 'package:panaderia_nicol_pos/screens/core/usuario_activo.dart';
import 'package:panaderia_nicol_pos/screens/salon_screen.dart';
import 'package:panaderia_nicol_pos/screens/ventas_screen.dart';
import 'custom_top_bar.dart';
import 'sidebar.dart';
import '../usuarios_screen.dart';
import '../clientes_screen.dart';
import '../mesas_screen.dart';
import '../proveedores_screen.dart';
import '../categorias_screen.dart';
import '../productos_screen.dart';
import '../cajas_screen.dart';
import '../ventas_screen.dart';

class MainLayout extends StatefulWidget {
  final String rol;
  final String nombreUsuario; // ← recomendado

  const MainLayout({
    super.key,
    required this.rol,
    required this.nombreUsuario,
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  bool _sidebarCollapsed = false;
  String _currentSection = '';

  @override
  void initState() {
    super.initState();

    /// 🔑 ROL → SECCIÓN INICIAL
    _currentSection =
    widget.rol == 'Administrador' ? 'dashboard' : 'venta_rapida';
  }


  Future<void> _seleccionarSeccion(String section) async {
    if (section == 'cajas') {
      final permitido = await _solicitarClaveParaCajas();
      if (!permitido) return;
    }

    if (!mounted) return;
    setState(() => _currentSection = section);
  }

  Future<bool> _solicitarClaveParaCajas() async {
    final idUsuario = UsuarioActivo().id;

    if (idUsuario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se encontró el usuario activo. Inicia sesión nuevamente.'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    final nombreUsuario =
        UsuarioActivo().nombre ?? UsuarioActivo().usuario ?? 'usuario activo';

    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ClaveCajasDialog(
        idUsuario: idUsuario,
        nombreUsuario: nombreUsuario,
      ),
    );

    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      body: Column(
        children: [
          /// 🔝 TOP BAR (YA NO FLOTA)
          CustomTopBar(
            section: _currentSection,
            onMenuTap: () {
              setState(() => _sidebarCollapsed = !_sidebarCollapsed);
            }, sectionTitle: '', userName: '',
          ),

          /// CONTENIDO PRINCIPAL
          Expanded(
            child: Row(
              children: [
                /// SIDEBAR
                Sidebar(
                  collapsed: _sidebarCollapsed,
                  onToggle: () {
                    setState(() => _sidebarCollapsed = !_sidebarCollapsed);
                  },
                  onSelect: (section) async {
                    await _seleccionarSeccion(section);
                  },
                ),

                /// CONTENIDO CENTRAL
                Expanded(
                  child: _buildContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 🧠 MAPEA CLAVES → TÍTULOS HUMANOS
  String _mapSectionTitle(String section) {
    switch (section) {
      case 'dashboard':
        return 'Dashboard';
      case 'venta_rapida':
        return 'Venta rápida';
      default:
        return 'Sección';
    }
  }

  Widget _buildContent() {
    switch (_currentSection) {
      case 'dashboard':
        return const Center(child: Text('Dashboard'));
      case 'salon':
        return const SalonScreen(idUsuario: 1,);
      case 'venta_rapida':
        return const VentasScreen(idUsuario: 1,);
      case 'productos':
        return const ProductosScreen();
      case 'categorias':
        return const CategoriasScreen();
      case 'proveedores':
        return const ProveedoresScreen();
      case 'usuarios':
        return const UsuariosScreen();
      case 'clientes':
        return const ClientesScreen();
      case 'mesas':
        return const MesasScreen();
      case 'cajas':
        return const CajasScreen();
      default:
        return const Center(child: Text('Sección'));
    }
  }
}
class _ClaveCajasDialog extends StatefulWidget {
  final int idUsuario;
  final String nombreUsuario;

  const _ClaveCajasDialog({
    required this.idUsuario,
    required this.nombreUsuario,
  });

  @override
  State<_ClaveCajasDialog> createState() => _ClaveCajasDialogState();
}

class _ClaveCajasDialogState extends State<_ClaveCajasDialog> {
  final TextEditingController _claveCtrl = TextEditingController();

  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _claveCtrl.dispose();
    super.dispose();
  }

  Future<void> _validarClave() async {
    if (_cargando) return;

    final clave = _claveCtrl.text.trim();

    if (clave.isEmpty) {
      setState(() {
        _error = 'Ingresa la clave del usuario actual';
      });
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    final res = await LoginService().verificarClaveUsuario(
      idUsuario: widget.idUsuario,
      contrasena: clave,
    );

    if (!mounted) return;

    if (res['success'] == true) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _cargando = false;
      _error = (res['message'] ?? res['error'] ?? 'Clave incorrecta').toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFc0733d).withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: Color(0xFFc0733d),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Validar acceso a cajas',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 390,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Por seguridad, ingresa la clave del usuario actual (${widget.nombreUsuario}).',
                style: const TextStyle(height: 1.35),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _claveCtrl,
                autofocus: true,
                obscureText: true,
                enabled: !_cargando,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: 'Clave',
                  prefixIcon: const Icon(Icons.key_rounded),
                  errorText: _error,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSubmitted: (_) => _validarClave(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _cargando ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFc0733d),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _cargando ? null : _validarClave,
          icon: _cargando
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
              : const Icon(Icons.check_rounded, size: 18),
          label: Text(_cargando ? 'Validando...' : 'Ingresar'),
        ),
      ],
    );
  }
}
