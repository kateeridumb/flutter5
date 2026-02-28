import 'package:flutter/material.dart';

void main() {
  runApp(const JotApp());
}

class JotApp extends StatelessWidget {
  const JotApp({super.key});

  static const Color _accent = Color(0xFFE91E8C);
  static const Color _accentLight = Color(0xFFFFE4EC);
  static const Color _accentDark = Color(0xFFAD1457);
  static const Color _surface = Color(0xFFFFF5F8);
  static const Color _cardBg = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Заметки',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _accent,
          primary: _accent,
          secondary: const Color(0xFFF48FB1),
          surface: _surface,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: _surface,
        appBarTheme: const AppBarTheme(
          backgroundColor: _accent,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: _cardBg,
          elevation: 2,
          shadowColor: _accent.withValues(alpha: 0.15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _accent, width: 2),
          ),
          prefixIconColor: _accent,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _accent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: _accentDark,
            side: const BorderSide(color: _accent),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const MemoListPage(),
    );
  }
}

class MemoListPage extends StatefulWidget {
  const MemoListPage({super.key});

  @override
  State<MemoListPage> createState() => _MemoListPageState();
}

class _MemoListPageState extends State<MemoListPage> {
  final TextEditingController _inputField = TextEditingController();
  final List<String> _entries = [];
  int? _itemBeingEdited;

  bool get _isEditing => _itemBeingEdited != null;

  @override
  void dispose() {
    _inputField.dispose();
    super.dispose();
  }

  void _commitMemo() {
    final value = _inputField.text.trim();
    if (value.isEmpty) return;

    setState(() {
      if (_itemBeingEdited != null) {
        _entries[_itemBeingEdited!] = value;
        _itemBeingEdited = null;
      } else {
        _entries.add(value);
      }
      _inputField.clear();
    });
  }

  void _openForEdit(int index) {
    setState(() {
      _itemBeingEdited = index;
      _inputField.text = _entries[index];
    });
  }

  void _dropMemo(int index) {
    setState(() {
      _entries.removeAt(index);
      if (_itemBeingEdited == index) {
        _itemBeingEdited = null;
        _inputField.clear();
      } else if (_itemBeingEdited != null && _itemBeingEdited! > index) {
        _itemBeingEdited = _itemBeingEdited! - 1;
      }
    });
  }

  void _closeEdit() {
    setState(() {
      _itemBeingEdited = null;
      _inputField.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои заметки'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildInputCard(context),
            const SizedBox(height: 24),
            _buildSectionHeader(),
            const SizedBox(height: 10),
            Expanded(child: _buildContent(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _inputField,
              decoration: InputDecoration(
                labelText: _isEditing ? 'Редактирование заметки' : 'Новая заметка',
                hintText: 'Введите текст заметки...',
                prefixIcon: const Icon(Icons.edit_note),
              ),
              maxLines: 3,
              minLines: 1,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _commitMemo,
                    icon: Icon(_isEditing ? Icons.check_circle : Icons.add_circle_outline),
                    label: Text(_isEditing ? 'Обновить' : 'Сохранить'),
                  ),
                ),
                if (_isEditing) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _closeEdit,
                      icon: const Icon(Icons.close),
                      label: const Text('Отмена'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        Icon(Icons.article_outlined, size: 22, color: JotApp._accentDark),
        const SizedBox(width: 8),
        Text(
          'Список заметок (${_entries.length})',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_entries.isEmpty) {
      return _buildEmptyState();
    }
    return ListView.builder(
      itemCount: _entries.length,
      itemBuilder: (context, index) => _buildMemoTile(context, index),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_stories_outlined,
            size: 72,
            color: JotApp._accent.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 20),
          Text(
            'У вас пока нет заметок',
            style: TextStyle(
              fontSize: 17,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Добавьте первую заметку выше',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemoTile(BuildContext context, int index) {
    final isActive = _itemBeingEdited == index;
    final content = _entries[index];

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: isActive ? JotApp._accentLight : null,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: isActive ? JotApp._accent : JotApp._accent.withValues(alpha: 0.4),
          child: Text(
            '${index + 1}',
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        title: Text(
          content,
          style: TextStyle(
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? JotApp._accentDark : null,
          ),
        ),
        subtitle: isActive
            ? const Text(
                'Редактируется...',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: JotApp._accentDark,
                  fontSize: 12,
                ),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Icons.edit_outlined,
                color: isActive ? JotApp._accentDark : Colors.grey[600],
              ),
              onPressed: () => _openForEdit(index),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red[400]),
              onPressed: () => _dropMemo(index),
            ),
          ],
        ),
        onTap: () => _openForEdit(index),
      ),
    );
  }
}
