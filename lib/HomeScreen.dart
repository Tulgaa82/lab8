import 'package:flutter/material.dart';
import 'User.dart';
import 'http_helper.dart';
import 'UserFormScreen.dart';
import 'UserDetailScreen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HttpHelper _httpHelper = HttpHelper();
  List<User> _users = [];
  List<User> _filteredUsers = [];
  bool _isLoading = false;
  String _errorMessage = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _searchController.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterUsers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredUsers = _users.where((u) {
        return u.name.toLowerCase().contains(query) ||
            u.city.toLowerCase().contains(query);
      }).toList();
    });
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final users = await _httpHelper.getUserList();
      setState(() {
        _users = users;
        _filteredUsers = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _addUser() async {
    final result = await Navigator.of(context).push<User>(
      MaterialPageRoute(builder: (_) => const UserFormScreen()),
    );
    if (result != null) {
      try {
        setState(() => _isLoading = true);
        await _httpHelper.postUser(result);
        _showSnackBar('Хэрэглэгч амжилттай нэмэгдлээ ✓', isSuccess: true);
        await _loadUsers();
      } catch (e) {
        setState(() => _isLoading = false);
        _showSnackBar('Алдаа: ${e.toString()}');
      }
    }
  }

  Future<void> _editUser(User user) async {
    final result = await Navigator.of(context).push<User>(
      MaterialPageRoute(builder: (_) => UserFormScreen(user: user)),
    );
    if (result != null) {
      try {
        setState(() => _isLoading = true);
        await _httpHelper.putUser(result);
        _showSnackBar('Мэдээлэл амжилттай засварлагдлаа ✓', isSuccess: true);
        await _loadUsers();
      } catch (e) {
        setState(() => _isLoading = false);
        _showSnackBar('Алдаа: ${e.toString()}');
      }
    }
  }

  Future<void> _deleteUser(User user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A2632),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Устгах уу?',
          style: TextStyle(
              color: Color(0xFF00E5FF), fontFamily: 'monospace', fontSize: 18),
        ),
        content: Text(
          '${user.name}-г устгах гэж байна. Та итгэлтэй байна уу?',
          style:
              const TextStyle(color: Colors.white70, fontFamily: 'monospace'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Болих',
                style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4757),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Устгах',
                style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        setState(() => _isLoading = true);
        await _httpHelper.deleteUser(user.id);
        _showSnackBar('${user.name} устгагдлаа', isSuccess: true);
        await _loadUsers();
      } catch (e) {
        setState(() => _isLoading = false);
        _showSnackBar('Алдаа: ${e.toString()}');
      }
    }
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'monospace'),
        ),
        backgroundColor:
            isSuccess ? const Color(0xFF00C853) : const Color(0xFFFF4757),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1923),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1923),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'USER MANAGER',
              style: TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF00E5FF),
                letterSpacing: 3,
              ),
            ),
            Text(
              'WireMock Cloud API',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                color: Colors.white38,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
            onPressed: _loadUsers,
            tooltip: 'Дахин ачаалах',
          ),
        ],
      ),
      body: Column(
        children: [
          // Хайлтын хэсэг
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              style:
                  const TextStyle(color: Colors.white, fontFamily: 'monospace'),
              decoration: InputDecoration(
                hintText: 'Нэр эсвэл хотоор хайх...',
                hintStyle: const TextStyle(
                    color: Colors.white38, fontFamily: 'monospace'),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF00E5FF)),
                filled: true,
                fillColor: const Color(0xFF1A2632),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // Тоолуур
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${_filteredUsers.length} хэрэглэгч',
                  style: const TextStyle(
                    color: Colors.white38,
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // Жагсаалт
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00E5FF)))
                : _errorMessage.isNotEmpty
                    ? _buildError()
                    : _filteredUsers.isEmpty
                        ? _buildEmpty()
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                            itemCount: _filteredUsers.length,
                            itemBuilder: (ctx, i) =>
                                _buildUserCard(_filteredUsers[i]),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addUser,
        backgroundColor: const Color(0xFF00E5FF),
        foregroundColor: const Color(0xFF0F1923),
        icon: const Icon(Icons.person_add),
        label: const Text(
          'НЭМЭХ',
          style: TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5),
        ),
      ),
    );
  }

  Widget _buildUserCard(User user) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => UserDetailScreen(user: user)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2632),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2A3F52)),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0F1923),
                border:
                    Border.all(color: const Color(0xFF00E5FF), width: 1.5),
              ),
              child: Center(
                child: Text(
                  user.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF00E5FF),
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Мэдээлэл
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '#${user.id}',
                        style: const TextStyle(
                          color: Colors.white24,
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 12, color: Colors.white38),
                      const SizedBox(width: 3),
                      Text(
                        user.city,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.cake, size: 12, color: Colors.white38),
                      const SizedBox(width: 3),
                      Text(
                        '${user.age}',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Хобби chips
                  Wrap(
                    spacing: 5,
                    runSpacing: 3,
                    children: user.hobbies
                        .take(2)
                        .map((h) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00E5FF).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                h,
                                style: const TextStyle(
                                  color: Color(0xFF00E5FF),
                                  fontSize: 10,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            // Үйлдлийн товчнууд
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      size: 20, color: Colors.white54),
                  onPressed: () => _editUser(user),
                  tooltip: 'Засварлах',
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      size: 20, color: Color(0xFFFF4757)),
                  onPressed: () => _deleteUser(user),
                  tooltip: 'Устгах',
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, color: Color(0xFFFF4757), size: 48),
            const SizedBox(height: 16),
            const Text(
              'API холболт амжилтгүй',
              style: TextStyle(
                color: Color(0xFFFF4757),
                fontFamily: 'monospace',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage,
              style: const TextStyle(
                color: Colors.white38,
                fontFamily: 'monospace',
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadUsers,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF),
                foregroundColor: const Color(0xFF0F1923),
              ),
              child: const Text('Дахин оролдох',
                  style: TextStyle(fontFamily: 'monospace')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, color: Colors.white24, size: 64),
          SizedBox(height: 16),
          Text(
            'Хэрэглэгч олдсонгүй',
            style: TextStyle(
              color: Colors.white38,
              fontFamily: 'monospace',
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}