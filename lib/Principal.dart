import 'package:flutter/material.dart';
import 'package:flutter_sql/database/bd.dart';

class Principal extends StatefulWidget {
  const Principal({Key? key}) : super(key: key);

  @override
  _PrincipalState createState() => _PrincipalState();
}

class _PrincipalState extends State<Principal> {
  // Lista de itens do banco
  List<Map<String, dynamic>> _lista = [];

  // Controllers
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshTutorials(); // Carrega dados ao iniciar
  }

  // Buscar todos os itens no banco
  Future<void> _refreshTutorials() async {
    final data = await SqlDb.buscarTodos();
    setState(() => _lista = data);
  }

  // Mostrar formulário para adicionar/editar
  void _showForm(int? id) async {
    if (id != null) {
      final existingItem =
      _lista.firstWhere((element) => element['id'] == id);
      _titleController.text = existingItem['title'];
      _descriptionController.text = existingItem['description'];
    } else {
      _titleController.clear();
      _descriptionController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white70,
      elevation: 5,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          top: 15,
          left: 15,
          right: 15,
          bottom: MediaQuery.of(context).viewInsets.bottom + 120,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'Título'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(hintText: 'Descrição'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (id == null) {
                  await _addItem();
                } else {
                  await _updateItem(id);
                }
                Navigator.of(context).pop();
              },
              child: Text(id == null ? 'Novo' : 'Alterar'),
            ),
          ],
        ),
      ),
    );
  }

  // Inserir item no banco
  Future<void> _addItem() async {
    await SqlDb.insert(_titleController.text, _descriptionController.text);
    _refreshTutorials();
  }

  // Atualizar item no banco
  Future<void> _updateItem(int id) async {
    await SqlDb.atualizarItem(
      id,
      _titleController.text,
      _descriptionController.text,
    );
    _refreshTutorials();
  }

  // Deletar item do banco
  Future<void> _deleteItem(int id) async {
    await SqlDb.deletarItem(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Item deletado com sucesso!')),
    );
    _refreshTutorials();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aplicação com SQLite'),
        centerTitle: true,
        backgroundColor: Colors.orangeAccent,
      ),
      body: ListView.builder(
        itemCount: _lista.length,
        itemBuilder: (context, index) => Card(
          color: Colors.orange[200],
          margin: const EdgeInsets.all(15),
          child: ListTile(
            title: Text(_lista[index]['title']),
            subtitle: Text(_lista[index]['description']),
            trailing: SizedBox(
              width: 100,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showForm(_lista[index]['id']),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _deleteItem(_lista[index]['id']),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orangeAccent,
        child: const Icon(Icons.add),
        onPressed: () => _showForm(null),
      ),
    );
  }
}
