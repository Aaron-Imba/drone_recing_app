import 'package:flutter/material.dart';
import '../models/circuito.dart';
import '../services/api_service.dart';

class CircuitosPage extends StatefulWidget {
  const CircuitosPage({super.key});

  @override
  State<CircuitosPage> createState() => _CircuitosPageState();
}

class _CircuitosPageState extends State<CircuitosPage> {
  final ApiService api = ApiService();
  final TextEditingController _searchController = TextEditingController();
  
  List<Circuito> todosLosCircuitos = [];
  List<Circuito> circuitosFiltrados = [];
  
  int paginaActual = 0;
  final int itemsPorPagina = 10;
  
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      todosLosCircuitos = await api.getCircuitos();
      _filtrarLista(_searchController.text);
    } catch (e) {
      errorMessage = "Error de conexión.";
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _filtrarLista(String query) {
    setState(() {
      if (query.isEmpty) {
        circuitosFiltrados = List.from(todosLosCircuitos);
      } else {
        circuitosFiltrados = todosLosCircuitos
            .where((c) => c.nombrePista.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
      paginaActual = 0; 
    });
  }

  void _showForm([Circuito? c]) {
    final nombreCtrl = TextEditingController(text: c?.nombrePista ?? '');
    final ubicacionCtrl = TextEditingController(text: c?.ubicacionSecreta ?? '');
    final difCtrl = TextEditingController(text: c?.nivelDificultad.toString() ?? '');
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(c == null ? 'Nuevo Circuito' : 'Editar Circuito'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre Pista')),
            TextField(controller: ubicacionCtrl, decoration: const InputDecoration(labelText: 'Ubicación Secreta')),
            TextField(controller: difCtrl, decoration: const InputDecoration(labelText: 'Dificultad (1-5)'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final nuevo = Circuito(
                id: c?.id ?? '',
                nombrePista: nombreCtrl.text,
                ubicacionSecreta: ubicacionCtrl.text,
                nivelDificultad: int.tryParse(difCtrl.text) ?? 1,
                operativa: c?.operativa ?? true,
                fechaInauguracion: c?.fechaInauguracion ?? DateTime.now(),
              );
              Navigator.pop(ctx);
              setState(() => isLoading = true);
              try {
                if (c == null) {
                  await api.createCircuito(nuevo);
                } else {
                  await api.updateCircuito(c.id, nuevo);
                }
                await _loadData();
              } catch (e) {
                setState(() {
                  isLoading = false;
                  errorMessage = "Error al guardar.";
                });
              }
            },
            child: const Text('Guardar'),
          )
        ],
      ),
    );
  }

  void _confirmarEliminacion(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar este circuito? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF44336)),
            onPressed: () async {
              Navigator.pop(ctx); // Cierra el diálogo
              setState(() => isLoading = true);
              try {
                await api.deleteCircuito(id);
                await _loadData();
              } catch (e) {
                setState(() {
                  isLoading = false;
                  errorMessage = "Error al eliminar.";
                });
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (errorMessage != null) return Center(child: Text(errorMessage!));

    final totalPaginas = (circuitosFiltrados.length / itemsPorPagina).ceil();
    final itemsMostrar = circuitosFiltrados
        .skip(paginaActual * itemsPorPagina)
        .take(itemsPorPagina)
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Buscar Circuito', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _searchController,
              onChanged: _filtrarLista,
              decoration: InputDecoration(
                hintText: 'Ej. Cañón del Desierto...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
            const SizedBox(height: 10),
            
            if (circuitosFiltrados.isEmpty)
              const Expanded(child: Center(child: Text('No hay circuitos.')))
            else
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: itemsMostrar.map((c) => Flexible(
                    fit: FlexFit.loose,
                    child: Card(
                      color: const Color(0xFFF7F2FA),
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(c.nombrePista, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  const SizedBox(height: 4),
                                  Text('ID: ${c.id} | Dif: ${c.nivelDificultad}', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                                  Text('Ubic: ${c.ubicacionSecreta}', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                                ],
                              ),
                            ),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.edit, size: 20, color: Color(0xFF6750A4)),
                              onPressed: () => _showForm(c),
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.delete, size: 20, color: Color(0xFFF44336)),
                              onPressed: () => _confirmarEliminacion(c.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )).toList(),
                ),
              ),
              
            if (circuitosFiltrados.length >= 10)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left, size: 30),
                      onPressed: paginaActual > 0 ? () => setState(() => paginaActual--) : null,
                    ),
                    Text('Resultados: ${paginaActual + 1} de $totalPaginas', style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, size: 30),
                      onPressed: paginaActual < totalPaginas - 1 ? () => setState(() => paginaActual++) : null,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        backgroundColor: const Color(0xFFE8DEF8),
        child: const Icon(Icons.add, color: Color(0xFF1D192B)),
      ),
    );
  }
}