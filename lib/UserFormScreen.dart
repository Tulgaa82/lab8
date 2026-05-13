import 'package:flutter/material.dart';
import 'User.dart';

class UserFormScreen extends StatefulWidget {
  final User? user; // null бол шинэ нэмэх, утга байвал засварлах

  const UserFormScreen({super.key, this.user});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _cityController;
  late TextEditingController _ageController;
  late TextEditingController _hobbiesController;

  bool get _isEditing => widget.user != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user?.name ?? '');
    _cityController = TextEditingController(text: widget.user?.city ?? '');
    _ageController =
        TextEditingController(text: widget.user?.age.toString() ?? '');
    _hobbiesController =
        TextEditingController(text: widget.user?.hobbies.join(', ') ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _ageController.dispose();
    _hobbiesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final hobbies = _hobbiesController.text
          .split(',')
          .map((h) => h.trim())
          .where((h) => h.isNotEmpty)
          .toList();

      final user = User(
        id: widget.user?.id ?? DateTime.now().millisecondsSinceEpoch % 10000,
        name: _nameController.text.trim(),
        city: _cityController.text.trim(),
        age: int.parse(_ageController.text.trim()),
        hobbies: hobbies,
      );

      Navigator.of(context).pop(user);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1923),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1923),
        foregroundColor: Colors.white,
        title: Text(
          _isEditing ? 'Засварлах' : 'Шинэ хэрэглэгч',
          style: const TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            color: Color(0xFF00E5FF),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF00E5FF)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildField(
                controller: _nameController,
                label: 'Нэр',
                icon: Icons.person_outline,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Нэр оруулна уу' : null,
              ),
              const SizedBox(height: 16),
              _buildField(
                controller: _cityController,
                label: 'Хот',
                icon: Icons.location_city_outlined,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Хот оруулна уу' : null,
              ),
              const SizedBox(height: 16),
              _buildField(
                controller: _ageController,
                label: 'Нас',
                icon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Нас оруулна уу';
                  final n = int.tryParse(v);
                  if (n == null || n < 0 || n > 150) return 'Зөв нас оруулна уу';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildField(
                controller: _hobbiesController,
                label: 'Хобби (таслалаар тусгаарлана)',
                icon: Icons.interests_outlined,
                maxLines: 3,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Хобби оруулна уу' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: const Color(0xFF0F1923),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  _isEditing ? 'ХАДГАЛАХ' : 'НЭМЭХ',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 2,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF00E5FF), fontSize: 13),
        prefixIcon: Icon(icon, color: const Color(0xFF00E5FF), size: 20),
        filled: true,
        fillColor: const Color(0xFF1A2632),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF2A3F52)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF2A3F52)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF00E5FF), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFFF4757)),
        ),
      ),
    );
  }
}