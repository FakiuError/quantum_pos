import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:panaderia_nicol_pos/screens/core/usuario_activo.dart';

class LoginService {
  final String _baseUrl = 'http://200.7.100.146/api-panaderia_nicol/pos';

  Future<Map<String, dynamic>?> login(String username, String password) async {
    final Map<String, String> requestBody = {
      'usuario': username,
      'contrasena': password,
    };

    final url = Uri.parse('$_baseUrl/login.php');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      final Map<String, dynamic> responseData =
      json.decode(response.body);

      // ✅ GUARDAR USUARIO ACTIVO SI EL LOGIN ES EXITOSO
      if (responseData['success'] == true) {
        UsuarioActivo().id = responseData['id'];
        UsuarioActivo().nombre = responseData['nombre'];
        UsuarioActivo().usuario = responseData['usuario'];
        UsuarioActivo().rol = responseData['rol'];
      }

      return responseData;

    } catch (e) {
      print('Excepción al conectar con el servidor: $e');
      return {
        'success': false,
        'message':
        'No se pudo conectar al servidor. Verifica tu conexión.'
      };
    }
  }

  Future<Map<String, dynamic>> verificarClaveUsuario({
    required int idUsuario,
    required String contrasena,
  }) async {
    final url = Uri.parse('$_baseUrl/usuarios_verificar_clave.php');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'id_usuario': idUsuario,
          'contrasena': contrasena,
        }),
      );

      if (response.body.trim().isEmpty) {
        return {
          'success': false,
          'message': 'Respuesta vacía del servidor',
        };
      }

      final decoded = json.decode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : Map<String, dynamic>.from(decoded);
    } catch (e) {
      return {
        'success': false,
        'message': 'No se pudo verificar la clave. Verifica tu conexión.',
      };
    }
  }

}
