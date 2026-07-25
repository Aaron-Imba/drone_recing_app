import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/circuito.dart';
import '../models/dron.dart';

class ApiService {
  static const String _baseUrlCircuitos = 'https://6a63a5f9b30b52361e1a8a72.mockapi.io/circuitos';
  static const String _baseUrlDrones = 'https://6a63a5f9b30b52361e1a8a72.mockapi.io/drones';
  
  // Límite de tiempo para evitar pantallas de carga infinitas
  static const _timeout = Duration(seconds: 10); 

  Future<List<Circuito>> getCircuitos() async {
    final response = await http.get(Uri.parse(_baseUrlCircuitos)).timeout(_timeout);
    if (response.statusCode == 200) {
      Iterable l = json.decode(response.body);
      return List<Circuito>.from(l.map((model) => Circuito.fromJson(model)));
    }
    throw Exception('Error cargando circuitos');
  }

  Future<void> createCircuito(Circuito circuito) async {
    await http.post(Uri.parse(_baseUrlCircuitos),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(circuito.toJson())).timeout(_timeout);
  }

  Future<void> updateCircuito(String id, Circuito circuito) async {
    await http.put(Uri.parse('$_baseUrlCircuitos/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(circuito.toJson())).timeout(_timeout);
  }

  Future<void> deleteCircuito(String id) async {
    await http.delete(Uri.parse('$_baseUrlCircuitos/$id')).timeout(_timeout);
  }

  Future<List<Dron>> getDrones() async {
    final response = await http.get(Uri.parse(_baseUrlDrones)).timeout(_timeout);
    if (response.statusCode == 200) {
      Iterable l = json.decode(response.body);
      return List<Dron>.from(l.map((model) => Dron.fromJson(model)));
    }
    throw Exception('Error cargando drones');
  }

  Future<void> createDron(Dron dron) async {
    await http.post(Uri.parse(_baseUrlDrones),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(dron.toJson())).timeout(_timeout);
  }

  Future<void> updateDron(String id, Dron dron) async {
    await http.put(Uri.parse('$_baseUrlDrones/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(dron.toJson())).timeout(_timeout);
  }

  Future<void> deleteDron(String id) async {
    await http.delete(Uri.parse('$_baseUrlDrones/$id')).timeout(_timeout);
  }
}