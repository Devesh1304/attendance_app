import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async'; 

// --- CONFIGURATION ---
// IMPORTANT: Replace this with your NEW Deployment URL
const String SCRIPT_URL = "https://script.google.com/macros/s/AKfycbz3IxCp0H0nTeacObEcck1P5b-3HIshhXZzr9uh37dkEkMnh6BqXgFJTC3awddIII71/exec";
// ---------------------

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: MainNavigationController(),
  ));
}

// ==========================================
// 1. MAIN CONTROLLER (With Side Drawer)
// ==========================================
class MainNavigationController extends StatefulWidget {
  const MainNavigationController({super.key});

  @override
  _MainNavigationControllerState createState() => _MainNavigationControllerState();
}

class _MainNavigationControllerState extends State<MainNavigationController> {
  int _selectedIndex = 0;
  String _currentTitle = "Dashboard"; 

  // The 4 Screens
  final List<Widget> _pages = [
    const DashboardTab(),
    const AttendanceTab(),
    const MemberListTab(), // This is now the Smart API version
    const EventsListTab(),
  ];

  // Function to switch tabs
  void _onItemTapped(int index, String title) {
    setState(() {
      _selectedIndex = index;
      _currentTitle = title;
    });
    Navigator.pop(context); // Close the drawer
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // A. The Top Bar
      appBar: AppBar(
        title: Text(_currentTitle),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      
      // B. The Side Menu (Drawer) 
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Drawer Header
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Colors.indigo),
              accountName: Text("NNDYM Lunawada", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              accountEmail: Text("Community App"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.people, size: 40, color: Colors.indigo),
              ),
            ),

            // Navigation Links
            ListTile(
              leading: const Icon(Icons.dashboard, color: Colors.indigo),
              title: const Text('Dashboard'),
              selected: _selectedIndex == 0,
              onTap: () => _onItemTapped(0, "Dashboard"),
            ),
            ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.indigo),
              title: const Text('Attendance'),
              selected: _selectedIndex == 1,
              onTap: () => _onItemTapped(1, "Attendance"),
            ),
            ListTile(
              leading: const Icon(Icons.group, color: Colors.indigo),
              title: const Text('Members'),
              selected: _selectedIndex == 2,
              onTap: () => _onItemTapped(2, "Member List"),
            ),
            ListTile(
              leading: const Icon(Icons.event, color: Colors.indigo),
              title: const Text('Events'),
              selected: _selectedIndex == 3,
              onTap: () => _onItemTapped(3, "Events"),
            ),
            
            const Divider(), 
            
            ListTile(
              leading: const Icon(Icons.info, color: Colors.grey),
              title: const Text('About App'),
              onTap: () {
                Navigator.pop(context);
                showAboutDialog(
                  context: context,
                  applicationName: "NNDYM Lunawada",
                  applicationVersion: "1.0.0",
                  applicationIcon: const Icon(Icons.people, size: 50, color: Colors.indigo),
                  children: [
                    const SizedBox(height: 15),
                    const Text("This app manages attendance, events, and member details for the community."),
                    const SizedBox(height: 20),
                    const Text("Developed By:", style: TextStyle(fontWeight: FontWeight.bold)),
                    const Text("Dipak Kachhia", style: TextStyle(fontSize: 16, color: Colors.indigo)),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      
      // C. The Body
      body: _pages[_selectedIndex],
    );
  }
}

// ==========================================
// TAB 1: DASHBOARD (Auto-Highlights + Auto-Committee)
// ==========================================
class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});
  @override
  _DashboardTabState createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  List<String> _sliderPhotos = [];
  List<dynamic> _committeeMembers = []; // List to store President, Secretary, etc.
  bool _isLoadingSlider = true;
  bool _isLoadingCommittee = true;

  @override
  void initState() {
    super.initState();
    _fetchSliderPhotos();
    _fetchCommittee(); // Fetch members when dashboard loads
  }

  // 1. Fetch Highlights
  Future<void> _fetchSliderPhotos() async {
    try {
      String url = "$SCRIPT_URL?action=getHighlights";
      var response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'Success') {
          setState(() {
            _sliderPhotos = List<String>.from(data['photos']);
            _isLoadingSlider = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingSlider = false);
    }
  }

  // 2. Fetch & Filter Committee Members
  Future<void> _fetchCommittee() async {
    try {
      String url = "$SCRIPT_URL?action=getMembers";
      var response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'Success') {
          List<dynamic> allMembers = data['members'];
          
          // FILTER LOGIC: Keep only if position is NOT 'Member' (Case insensitive)
          List<dynamic> filteredList = allMembers.where((m) {
            String pos = m['position'].toString().trim();
            return pos.isNotEmpty && pos.toLowerCase() != "member";
          }).toList();

          setState(() {
            _committeeMembers = filteredList;
            _isLoadingCommittee = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingCommittee = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Colors.indigo.shade50,
            child: const Column(
              children: [
                Text("Welcome To", style: TextStyle(fontSize: 18, color: Colors.grey)),
                Text("NNDYM Lunawada", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.indigo)),
              ],
            ),
          ),
          
          const SizedBox(height: 10),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("Latest Highlights", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          const SizedBox(height: 10),
          
          // Slider
          SizedBox(
            height: 200,
            child: _isLoadingSlider
                ? const Center(child: CircularProgressIndicator())
                : _sliderPhotos.isEmpty
                    ? const Center(child: Text("No Highlights Found"))
                    : PageView.builder(
                        itemCount: _sliderPhotos.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              image: DecorationImage(
                                image: NetworkImage(_sliderPhotos[index]),
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
          ),
          
          const SizedBox(height: 20),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("Committee Members", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          const SizedBox(height: 10),
          
          // Dynamic Committee List
          SizedBox(
            height: 140,
            child: _isLoadingCommittee
              ? const Center(child: CircularProgressIndicator())
              : _committeeMembers.isEmpty
                  ? const Center(child: Text("No Committee Found"))
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      itemCount: _committeeMembers.length,
                      itemBuilder: (context, index) {
                        return _CommitteeCard(
                          name: _committeeMembers[index]['name'],
                          role: _committeeMembers[index]['position'],
                          photoUrl: _committeeMembers[index]['photo'],
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}

// Widget for Committee Member (Updated to show Photo)
class _CommitteeCard extends StatelessWidget {
  final String name;
  final String role;
  final String photoUrl;

  const _CommitteeCard({
    required this.name, 
    required this.role, 
    required this.photoUrl
  });

  // Helper to fix Drive links (Same as in MemberList)
  String _getPhotoUrl(String rawLink) {
    if (rawLink.isEmpty) return "";
    if (rawLink.contains("drive.google.com")) {
      try {
        var id = rawLink.split("d/")[1].split("/")[0];
        return "https://drive.google.com/thumbnail?id=$id&sz=w200";
      } catch (e) { return rawLink; }
    }
    return rawLink;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          CircleAvatar(
            radius: 35, 
            backgroundColor: Colors.indigo.shade100,
            backgroundImage: photoUrl.isNotEmpty ? NetworkImage(_getPhotoUrl(photoUrl)) : null,
            child: photoUrl.isEmpty ? const Icon(Icons.person, color: Colors.indigo, size: 30) : null,
          ),
          const SizedBox(height: 8),
          Text(
            name, 
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            role, 
            style: const TextStyle(fontSize: 11, color: Colors.grey),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ==========================================
// TAB 2: ATTENDANCE
// ==========================================
class AttendanceTab extends StatefulWidget {
  const AttendanceTab({super.key});
  @override
  _AttendanceTabState createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab> {
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String _name = "";
  String _percentage = "--";
  String _scoreText = "";
  List<dynamic> _history = [];

  Future<void> _checkAttendance() async {
    if (_nameController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      String url = "$SCRIPT_URL?name=${_nameController.text.trim()}";
      var response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'Success') {
          setState(() {
            _name = data['name'];
            _percentage = "${data['percentage']}%";
            _scoreText = "${data['score']} / ${data['totalSessions']}";
            _history = data['history'];
            _isLoggedIn = true;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Name not found"), backgroundColor: Colors.red));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Connection Error"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _logout() {
    setState(() {
      _isLoggedIn = false;
      _nameController.clear();
      _history = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return _isLoggedIn ? _buildUserDashboard() : _buildLogin();
  }

  Widget _buildLogin() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Card(
          elevation: 5,
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.badge, size: 60, color: Colors.indigo),
                const SizedBox(height: 20),
                const Text("Member Login", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: "Enter Your Name", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                    onPressed: _isLoading ? null : _checkAttendance,
                    child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Check Attendance"),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserDashboard() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          color: Colors.indigo,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Hello, $_name", style: const TextStyle(color: Colors.white70, fontSize: 18)),
                  IconButton(onPressed: _logout, icon: const Icon(Icons.logout, color: Colors.white)),
                ],
              ),
              Text(_percentage, style: const TextStyle(color: Colors.white, fontSize: 50, fontWeight: FontWeight.bold)),
              Text("Score: $_scoreText", style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _history.length,
            itemBuilder: (context, index) {
              var item = _history[index];
              return Card(
                child: ListTile(
                  leading: Icon(Icons.circle, color: item['color'] == 'green' ? Colors.green : (item['color'] == 'orange' ? Colors.orange : Colors.red), size: 14),
                  title: Text(item['date'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Text(item['status']),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ==========================================
// TAB 3: MEMBER LIST (UPDATED: Connected to Sheet)
// ==========================================
class MemberListTab extends StatefulWidget {
  const MemberListTab({super.key});
  @override
  _MemberListTabState createState() => _MemberListTabState();
}

class _MemberListTabState extends State<MemberListTab> {
  List<dynamic> _members = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers() async {
    try {
      String url = "$SCRIPT_URL?action=getMembers";
      var response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'Success') {
          setState(() {
            _members = data['members'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    if (phone.isEmpty) return;
    final Uri url = Uri.parse("https://wa.me/$phone");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch WhatsApp';
    }
  }

  // Helper to fix Google Drive Photo Links so they show in app
  String _getPhotoUrl(String rawLink) {
    if (rawLink.isEmpty) return "";
    if (rawLink.contains("drive.google.com")) {
      try {
        var id = rawLink.split("d/")[1].split("/")[0];
        return "https://drive.google.com/thumbnail?id=$id&sz=w200";
      } catch (e) { return rawLink; }
    }
    return rawLink;
  }

  // POPUP DIALOG FOR MEMBER DETAILS
  void _showMemberDetails(Map<String, dynamic> member) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: member['photo'] != "" ? NetworkImage(_getPhotoUrl(member['photo'])) : null,
                child: member['photo'] == "" ? const Icon(Icons.person, size: 50) : null,
              ),
              const SizedBox(height: 15),
              Text(member['name'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.indigo), textAlign: TextAlign.center),
              Text(member['position'], style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold)),
              const Divider(height: 30),
              _detailRow(Icons.cake, "DOB", member['dob']),
              _detailRow(Icons.calendar_today, "Joined", member['doj']),
              _detailRow(Icons.phone, "Phone", member['phone']),
              _detailRow(Icons.location_on, "Address", member['address']),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close"))
          ],
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    if (value.isEmpty || value == "Session") return const SizedBox.shrink(); 
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.indigo),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                Text(value, style: const TextStyle(fontSize: 14)),
              ],
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _members.isEmpty
            ? const Center(child: Text("No Members Found"))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _members.length,
                itemBuilder: (context, index) {
                  var member = _members[index];
                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: ListTile(
                      onTap: () => _showMemberDetails(member), // Show Popup
                      leading: CircleAvatar(
                        backgroundColor: Colors.indigo.shade100,
                        backgroundImage: member['photo'] != "" ? NetworkImage(_getPhotoUrl(member['photo'])) : null,
                        child: member['photo'] == "" ? const Icon(Icons.person, color: Colors.indigo) : null,
                      ),
                      title: Text(member['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(member['position']),
                      trailing: IconButton(
                        icon: Icon(Icons.chat, color: member['phone'] != "" ? Colors.green : Colors.grey),
                        onPressed: () => _openWhatsApp(member['phone']),
                      ),
                    ),
                  );
                },
              );
  }
}

// ==========================================
// TAB 4: EVENTS LIST
// ==========================================
class EventsListTab extends StatelessWidget {
  const EventsListTab({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _EventCard(title: "Shakotsav", date: "Jan 2026", onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const GalleryScreen(eventName: "Shakotsav")));
        }),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  final String title;
  final String date;
  final VoidCallback onTap;
  const _EventCard({required this.title, required this.date, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50, height: 50,
          decoration: BoxDecoration(color: Colors.pink.shade100, borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.event, color: Colors.pink),
        ),
        title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        subtitle: Text(date),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

// ==========================================
// GALLERY SCREEN (Reuse)
// ==========================================
class GalleryScreen extends StatefulWidget {
  final String eventName;
  const GalleryScreen({super.key, required this.eventName});
  @override
  _GalleryScreenState createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<String> _photos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPhotos();
  }

  Future<void> _fetchPhotos() async {
    try {
      String url = "$SCRIPT_URL?action=getPhotos&eventName=${widget.eventName}";
      var response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'Success') {
          setState(() {
            _photos = List<String>.from(data['photos']);
            _isLoading = false;
          });
        } else {
            if (mounted) setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _downloadPhoto(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $uri';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(title: Text(widget.eventName), backgroundColor: Colors.indigo, foregroundColor: Colors.white),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _photos.isEmpty
              ? const Center(child: Text("No Photos Found"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _photos.length,
                  itemBuilder: (context, index) {
                    return Card(
                      elevation: 4, margin: const EdgeInsets.only(bottom: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                            child: Image.network(_photos[index], fit: BoxFit.cover, height: 200, width: double.infinity),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Photo", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                                  onPressed: () => _downloadPhoto(_photos[index]),
                                  icon: const Icon(Icons.download, size: 18),
                                  label: const Text("Download"),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}