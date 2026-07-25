import 'package:flutter/material.dart';
import '../models/dron.dart';
import '../services/api_service.dart';

class DronesPage extends StatefulWidget {
  const DronesPage({super.key});

  @override
  State<DronesPage> createState() => _DronesPageState();
}

class _DronesPageState extends State<DronesPage> {
  final ApiService api = ApiService();
  final TextEditingController _searchController = TextEditingController();
  
  List<Dron> todosLosDrones = [];
  List<Dron> dronesFiltrados = [];
  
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
      todosLosDrones = await api.getDrones();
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
        dronesFiltrados = List.from(todosLosDrones);
      } else {
        dronesFiltrados = todosLosDrones
            .where((d) => d.aliasPiloto.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
      paginaActual = 0;
    });
  }

  void _showForm([Dron? d]) {
    final aliasCtrl = TextEditingController(text: d?.aliasPiloto ?? '');
    final velCtrl = TextEditingController(text: d?.velocidadMaxKm.toString() ?? '');
    final chasisCtrl = TextEditingController(text: d?.tipoChasis ?? '');
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(d == null ? 'Nuevo Dron' : 'Editar Dron'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: aliasCtrl, decoration: const InputDecoration(labelText: 'Alias Piloto')),
            TextField(controller: velCtrl, decoration: const InputDecoration(labelText: 'Velocidad Max (km/h)'), keyboardType: TextInputType.number),
            TextField(controller: chasisCtrl, decoration: const InputDecoration(labelText: 'Tipo Chasis')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final nuevo = Dron(
                id: d?.id ?? '',
                aliasPiloto: aliasCtrl.text,
                velocidadMaxKm: double.tryParse(velCtrl.text) ?? 100.0,
                frecuenciaRadioGhz: d?.frecuenciaRadioGhz ?? 2.4,
                tipoChasis: chasisCtrl.text,
              );
              Navigator.pop(ctx);
              setState(() => isLoading = true);
              try {
                if (d == null) {
                  await api.createDron(nuevo);
                } else {
                  await api.updateDron(d.id, nuevo);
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
        content: const Text('¿Estás seguro de que deseas eliminar este dron? Esta acción no se puede deshacer.'),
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
                await api.deleteDron(id);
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

    final totalPaginas = (dronesFiltrados.length / itemsPorPagina).ceil();
    final itemsMostrar = dronesFiltrados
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
            const Text('Buscar Piloto/Dron', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _searchController,
              onChanged: _filtrarLista,
              decoration: InputDecoration(
                hintText: 'Ej. SkyRider99...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
            const SizedBox(height: 10),
            
            if (dronesFiltrados.isEmpty)
              const Expanded(child: Center(child: Text('No hay pilotos.')))
            else
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: itemsMostrar.map((d) => Flexible(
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
                                  Text(d.aliasPiloto, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  const SizedBox(height: 4),
                                  Text('ID: ${d.id} | Vel: ${d.velocidadMaxKm} km/h', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                                  Text('Chasis: ${d.tipoChasis}', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                                ],
                              ),
                            ),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.edit, size: 20, color: Color(0xFF6750A4)),
                              onPressed: () => _showForm(d),
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.delete, size: 20, color: Color(0xFFF44336)),
                              onPressed: () => _confirmarEliminacion(d.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )).toList(),
                ),
              ),
              
            if (dronesFiltrados.length >= 10)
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
        backgroundColor: const Color(0xFF2196F3),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}