import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:transss/kesanpesan.dart';
import 'package:transss/homepage.dart';
import 'package:transss/login.dart';
import '../util/local_storage.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  DateTime? _lastBackPressed;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // status bar transparan
        systemNavigationBarColor: Colors.transparent, // navbar transparan
        systemNavigationBarDividerColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  Future<bool> _onWillPop() async {
    final now = DateTime.now();
    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > Duration(seconds: 2)) {
      _lastBackPressed = now;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tekan sekali lagi untuk keluar'),
          duration: Duration(seconds: 2),
        ),
      );
      return false; // batal keluar aplikasi
    }
    return true; // keluar aplikasi
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 58, 165, 76),
        extendBodyBehindAppBar: true,
        body: SingleChildScrollView(
          // Agar bisa scroll jika form panjang
          child: Column(
            children: [
              Container(
                height: 40,
                color: const Color.fromARGB(255, 58, 165, 76),
              ),
              const CustomNavbar(),
              const ProfilePageContent(),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomNavbar extends StatelessWidget {
  const CustomNavbar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      color: Color.fromARGB(255, 58, 165, 76),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          InkWell(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const Homepage()),
              );
            },
            child: Row(
              children: const [
                Icon(Icons.home, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  "Home",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const History()),
              );
            },
            child: Row(
              children: const [
                Icon(Icons.history, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  "Kesan",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.person, color: Color.fromARGB(255, 58, 165, 76)),
                const SizedBox(width: 6),
                const Text(
                  "Profile",
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfilePageContent extends StatefulWidget {
  const ProfilePageContent({super.key});

  @override
  State<ProfilePageContent> createState() => _ProfilePageContentState();
}

class _ProfilePageContentState extends State<ProfilePageContent> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _notelpController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();

  bool _isEditing = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  // Load data dari local storage
  Future<void> _loadProfileData() async {
    try {
      Map<String, String> profileData = await LocalStorage.getProfile();

      setState(() {
        _usernameController.text = profileData['username'] ?? '';
        _emailController.text = profileData['email'] ?? '';
        _notelpController.text = profileData['phone'] ?? '';
        _genderController.text = profileData['gender'] ?? '';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat data profile: $e')));
    }
  }

  // Simpan perubahan profile
  Future<void> _saveProfile() async {
    try {
      await LocalStorage.saveProfile(
        email: _emailController.text.trim(),
        phone: _notelpController.text.trim(),
        gender: _genderController.text.trim(),
      );

      setState(() {
        _isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile berhasil disimpan!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan profile: $e')));
    }
  }

  // Batalkan editing
  void _cancelEdit() {
    setState(() {
      _isEditing = false;
    });
    _loadProfileData(); // Reload data original
  }

  // Dropdown untuk gender
  Widget _buildGenderDropdown() {
    return DropdownButtonFormField<String>(
      value: _genderController.text.isEmpty ? null : _genderController.text,
      decoration: const InputDecoration(
        labelText: 'Gender',
        border: OutlineInputBorder(),
      ),
      items: const [
        DropdownMenuItem(value: 'Laki-laki', child: Text('Laki-laki')),
        DropdownMenuItem(value: 'Perempuan', child: Text('Perempuan')),
      ],
      onChanged: _isEditing
          ? (value) {
              setState(() {
                _genderController.text = value ?? '';
              });
            }
          : null,
      hint: const Text('Pilih gender'),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        width: double.infinity,
        height: 400,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: 20),
          // Avatar / Profile Picture
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(100),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  offset: Offset(4, 4),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Center(
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
          ),
          SizedBox(height: 20),

          // Edit Button atau Save/Cancel Buttons
          if (!_isEditing)
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
              icon: const Icon(Icons.edit),
              label: const Text('Edit Profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 58, 165, 76),
                foregroundColor: Colors.white,
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _saveProfile,
                  icon: const Icon(Icons.save),
                  label: const Text('Simpan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _cancelEdit,
                  icon: const Icon(Icons.cancel),
                  label: const Text('Batal'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),

          SizedBox(height: 30),

          // Input Form
          Card(
            color: Colors.white,
            margin: const EdgeInsets.only(top: 10),
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Username (read-only)
                  TextField(
                    controller: _usernameController,
                    enabled: false, // Username tidak bisa diedit
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Email
                  TextField(
                    controller: _emailController,
                    enabled: _isEditing,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.email),
                      hintText: _isEditing ? 'Masukkan email Anda' : null,
                    ),
                  ),
                  SizedBox(height: 16),

                  // Nomor Telepon
                  TextField(
                    controller: _notelpController,
                    enabled: _isEditing,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Nomor Telepon',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.phone),
                      hintText: _isEditing
                          ? 'Masukkan nomor telepon Anda'
                          : null,
                    ),
                  ),
                  SizedBox(height: 16),

                  // Gender
                  _isEditing
                      ? _buildGenderDropdown()
                      : TextField(
                          controller: _genderController,
                          enabled: false,
                          decoration: const InputDecoration(
                            labelText: 'Gender',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.people),
                          ),
                        ),
                ],
              ),
            ),
          ),
          SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () async {
              await LocalStorage.logout(); // Logout pengguna
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => Login(), // Kembali ke halaman login
                ),
              );
            },
            icon: const Icon(Icons.logout_outlined),
            label: const Text('Log Out'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
          SizedBox(height: 40), // Extra space at bottom
        ],
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _notelpController.dispose();
    _genderController.dispose();
    super.dispose();
  }
}
