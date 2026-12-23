import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../admin/admin_home_screen.dart';
import '../cadete/cadete_home_screen.dart';
import '../cliente/cliente_home_screen.dart';
import '../comercio/comercio_home_screen.dart';

enum RolUsuario { vecino, cadete, comercio, admin }

class _UsuarioDemo {
  final String telefono;
  final String password;
  final String nombre;
  final RolUsuario rol;

  const _UsuarioDemo({
    required this.telefono,
    required this.password,
    required this.nombre,
    required this.rol,
  });
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _telefonoCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _ocultarPass = true;
  bool _cargando = false;

  // Usuarios mock para probar los 4 roles hasta conectar el backend
  static const List<_UsuarioDemo> _usuariosDemo = [
    _UsuarioDemo(
      telefono: '3735111111',
      password: '1234',
      nombre: 'Vecino Demo',
      rol: RolUsuario.vecino,
    ),
    _UsuarioDemo(
      telefono: '3735222222',
      password: '1234',
      nombre: 'Cadete Demo',
      rol: RolUsuario.cadete,
    ),
    _UsuarioDemo(
      telefono: '3735333333',
      password: '1234',
      nombre: 'Comercio Demo',
      rol: RolUsuario.comercio,
    ),
    _UsuarioDemo(
      telefono: '3735444444',
      password: '1234',
      nombre: 'Admin Demo',
      rol: RolUsuario.admin,
    ),
  ];

  @override
  void dispose() {
    _telefonoCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _ingresar() async {
    final tel = _telefonoCtrl.text.replaceAll(RegExp(r'\D'), '');
    final pass = _passwordCtrl.text.trim();

    if (tel.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresá tu WhatsApp y tu contraseña'),
        ),
      );
      return;
    }

    setState(() => _cargando = true);
    await Future.delayed(const Duration(milliseconds: 350));

    _UsuarioDemo? encontrado;
    for (final u in _usuariosDemo) {
      if (u.telefono == tel && u.password == pass) {
        encontrado = u;
        break;
      }
    }

    if (!mounted) return;
    setState(() => _cargando = false);

    if (encontrado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(
            'Número o contraseña incorrectos. Usá uno de los accesos demo de abajo.',
          ),
        ),
      );
      return;
    }

    _redirigirPorRol(encontrado.rol);
  }

  void _redirigirPorRol(RolUsuario rol) {
    Widget destino;
    switch (rol) {
      case RolUsuario.vecino:
        destino = const ClienteHomeScreen();
        break;
      case RolUsuario.cadete:
        destino = const CadeteHomeScreen();
        break;
      case RolUsuario.comercio:
        destino = const ComercioHomeScreen();
        break;
      case RolUsuario.admin:
        destino = const AdminHomeScreen();
        break;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => destino),
    );
  }

  void _autocompletarDemo(_UsuarioDemo u) {
    setState(() {
      _telefonoCtrl.text = u.telefono;
      _passwordCtrl.text = u.password;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.dark,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Espacio temporal para el logo hasta que te lo pase tu amigo
                ClipOval(
  child: Image.asset(
    'assets/icon/logo_traeme.png',
    width: 100,
    height: 100,
    fit: BoxFit.cover,
  ),
),
                const SizedBox(height: 14),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.8,
                    ),
                    children: [
                      TextSpan(
                        text: 'trae',
                        style: TextStyle(color: Colors.white),
                      ),
                      TextSpan(
                        text: '.me',
                        style: TextStyle(color: AppTheme.lime),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ingresá con tu cuenta para continuar',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 28),

                // Tarjeta blanca de Login
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Iniciar sesión',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.dark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _telefonoCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Tu número de WhatsApp',
                          hintText: 'Ej: 3735111111',
                          prefixIcon: const Icon(Icons.phone_outlined,
                              color: AppTheme.green),
                          filled: true,
                          fillColor: AppTheme.light,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _passwordCtrl,
                        obscureText: _ocultarPass,
                        onSubmitted: (_) => _ingresar(),
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock_outline,
                              color: AppTheme.green),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _ocultarPass = !_ocultarPass),
                            icon: Icon(
                              _ocultarPass
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppTheme.gray,
                            ),
                          ),
                          filled: true,
                          fillColor: AppTheme.light,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.dark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _cargando ? null : _ingresar,
                          child: _cargando
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppTheme.lime,
                                  ),
                                )
                              : const Text(
                                  'Entrar',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Accesos rápidos solo para pruebas (se borran al conectar API real)
                const Text(
                  'Accesos rápidos de prueba (clave: 1234)',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: _usuariosDemo.map((u) {
                    return ActionChip(
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                      side: const BorderSide(color: Colors.white24),
                      label: Text(
                        u.nombre.replaceAll(' Demo', ''),
                        style: const TextStyle(
                          color: AppTheme.lime,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      onPressed: () => _autocompletarDemo(u),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}