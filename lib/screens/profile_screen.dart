import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';

const Color kBabyBlue = Color(0xFF81D4FA);
const Color kBabyBlueStrong = Color(0xFF0277BD); // Azul más oscuro para que se lea bien

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;
  bool _isLoading = false; 

  final _escuelaCtrl = TextEditingController();
  final _cvUrlCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _discordUserCtrl = TextEditingController();
  final _discordIdCtrl = TextEditingController();
  final _hobbiesCtrl = TextEditingController();
  final _lunesCtrl = TextEditingController();
  final _martesCtrl = TextEditingController();
  final _miercolesCtrl = TextEditingController();
  final _juevesCtrl = TextEditingController();
  final _viernesCtrl = TextEditingController();
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _loadProfile(); 
  }

  @override
  void dispose() {
    _escuelaCtrl.dispose(); _cvUrlCtrl.dispose(); _whatsappCtrl.dispose();
    _discordUserCtrl.dispose(); _discordIdCtrl.dispose(); _hobbiesCtrl.dispose();
    _lunesCtrl.dispose(); _martesCtrl.dispose(); _miercolesCtrl.dispose();
    _juevesCtrl.dispose(); _viernesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final userId = supabase.auth.currentUser!.id;
      final data = await supabase.from('profiles').select().eq('id', userId).maybeSingle(); 
      if (data != null) {
        setState(() {
          _escuelaCtrl.text = data['escuela'] ?? ''; _cvUrlCtrl.text = data['cv_url'] ?? '';
          _whatsappCtrl.text = data['whatsapp'] ?? ''; _discordUserCtrl.text = data['discord_user'] ?? '';
          _discordIdCtrl.text = data['discord_id'] ?? ''; _hobbiesCtrl.text = data['hobbies'] ?? '';
          _lunesCtrl.text = data['horario_lunes'] ?? ''; _martesCtrl.text = data['horario_martes'] ?? '';
          _miercolesCtrl.text = data['horario_miercoles'] ?? ''; _juevesCtrl.text = data['horario_jueves'] ?? '';
          _viernesCtrl.text = data['horario_viernes'] ?? '';
          _avatarUrl = data['avatar_url']; 
        });
      }
    } catch (e) { /* Error */ } finally { if(mounted) setState(() => _isLoading = false); }
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
    try {
      final user = supabase.auth.currentUser;
      await supabase.from('profiles').upsert({
        'id': user!.id, 'email': user.email,
        'escuela': _escuelaCtrl.text, 'cv_url': _cvUrlCtrl.text, 'whatsapp': _whatsappCtrl.text,
        'discord_user': _discordUserCtrl.text, 'discord_id': _discordIdCtrl.text, 'hobbies': _hobbiesCtrl.text,
        'horario_lunes': _lunesCtrl.text, 'horario_martes': _martesCtrl.text, 'horario_miercoles': _miercolesCtrl.text,
        'horario_jueves': _juevesCtrl.text, 'horario_viernes': _viernesCtrl.text,
        'updated_at': DateTime.now().toIso8601String(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Perfil guardado'), backgroundColor: Colors.green));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally { setState(() => _isLoading = false); }
  }

  Future<void> _uploadProfilePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;
    setState(() => _isLoading = true);
    try {
      final userId = supabase.auth.currentUser!.id;
      final imageBytes = await image.readAsBytes();
      final fileExt = image.path.split('.').last;
      final fileName = '$userId/perfil_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      await supabase.storage.from('avatars').uploadBinary(fileName, imageBytes, fileOptions: const FileOptions(upsert: true));
      final imageUrl = supabase.storage.from('avatars').getPublicUrl(fileName);
      await supabase.from('profiles').upsert({'id': userId, 'avatar_url': imageUrl});
      await supabase.auth.updateUser(UserAttributes(data: {'avatar_url': imageUrl}));
      setState(() { _avatarUrl = imageUrl; });
    } catch (e) { /* Error */ } finally { setState(() => _isLoading = false); }
  }

  Future<void> _launchURL(String urlString) async {
    if (urlString.isEmpty) return;
    try { await launchUrl(Uri.parse(urlString), mode: LaunchMode.externalApplication); } catch (e) { /* Error */ }
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final displayAvatar = _avatarUrl ?? user?.userMetadata?['avatar_url'];

    if (_isLoading && _escuelaCtrl.text.isEmpty) return const Center(child: CircularProgressIndicator(color: kBabyBlueStrong));

    return Center( 
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: ConstrainedBox( 
          constraints: const BoxConstraints(maxWidth: 700), 
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20), 
            child: Column(
              children: [
                Stack(
                  children: [
                    InkWell(
                      onTap: _uploadProfilePhoto, 
                      borderRadius: BorderRadius.circular(60),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.5), shape: BoxShape.circle),
                        child: CircleAvatar(
                          radius: 55, backgroundColor: kBabyBlue,
                          backgroundImage: displayAvatar != null ? NetworkImage(displayAvatar) : null,
                          child: displayAvatar == null ? const Icon(Icons.person, size: 50, color: Colors.white) : null,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: kBabyBlueStrong, shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.8), borderRadius: BorderRadius.circular(20)),
                  child: Text(user?.email ?? "", style: TextStyle(color: Colors.blueGrey[800], fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 30),

                _buildSectionCard("Académico", Icons.school, [
                  _buildCompactField("Escuela", _escuelaCtrl),
                  Row(children: [
                    Expanded(child: _buildCompactField("Link CV", _cvUrlCtrl)),
                    const SizedBox(width: 10),
                    IconButton(onPressed: () => _launchURL(_cvUrlCtrl.text), icon: const Icon(Icons.open_in_new, color: kBabyBlueStrong))
                  ])
                ]),
                _buildSectionCard("Contacto", Icons.phone, [
                  _buildCompactField("WhatsApp", _whatsappCtrl),
                  Row(children: [
                    Expanded(child: _buildCompactField("Usuario Discord", _discordUserCtrl)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildCompactField("ID Discord", _discordIdCtrl)),
                  ])
                ]),
                _buildSectionCard("Horario", Icons.schedule, [
                  _buildCompactField("Lunes", _lunesCtrl), _buildCompactField("Martes", _martesCtrl),
                  _buildCompactField("Miércoles", _miercolesCtrl), _buildCompactField("Jueves", _juevesCtrl),
                  _buildCompactField("Viernes", _viernesCtrl),
                ]),
                _buildSectionCard("Intereses", Icons.palette, [_buildCompactField("Hobbies", _hobbiesCtrl, maxLines: 3)]),

                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity, height: 55, 
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _updateProfile,
                    icon: const Icon(Icons.save),
                    label: const Text("GUARDAR PERFIL", style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kBabyBlueStrong, foregroundColor: Colors.white,
                      elevation: 5, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), 
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // --- AQUÍ ESTÁ EL CAMBIO: BOTÓN "CERRAR SESIÓN" VISIBLE ---
                TextButton.icon(
                  onPressed: () => supabase.auth.signOut(),
                  icon: const Icon(Icons.logout, color: kBabyBlueStrong), // Icono AZUL FUERTE
                  label: const Text("CERRAR SESIÓN", style: TextStyle(color: kBabyBlueStrong, fontWeight: FontWeight.bold)), // Texto AZUL FUERTE
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.5), // Un fondo suavecito para que resalte más
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
                  ),
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: kBabyBlue.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: kBabyBlueStrong, size: 24),
            const SizedBox(width: 15),
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blueGrey[800])),
          ]),
          const Divider(height: 30),
          ...children,
        ],
      ),
    );
  }

  Widget _buildCompactField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15), 
      child: TextField(
        controller: controller, maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label, filled: true, fillColor: Colors.blueGrey.withOpacity(0.05),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        ),
      ),
    );
  }
}