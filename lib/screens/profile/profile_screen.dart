import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F9FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(
          color: Color(0xff6C3BFF),
        ),
        title: const Text(
          "Profile",
          style: TextStyle(
            color: Color(0xff1D2475),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 55,
              backgroundColor: Color(0xffEEE8FF),
              child: Icon(
                Icons.person,
                size: 60,
                color: Color(0xff6C3BFF),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Sudhakar",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xff1D2475),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "sudhakar@email.com",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 35),
            _profileTile(
              icon: Icons.edit_outlined,
              title: "Edit Profile",
              onTap: () {},
            ),
            _profileTile(
              icon: Icons.lock_outline,
              title: "Change Password",
              onTap: () {},
            ),
            _profileTile(
              icon: Icons.language_outlined,
              title: "Language",
              onTap: () {},
            ),
            _profileTile(
              icon: Icons.help_outline,
              title: "Help & Support",
              onTap: () {},
            ),
            _profileTile(
              icon: Icons.info_outline,
              title: "About AimNest",
              onTap: () {},
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () {},
                icon: const Icon(Icons.logout),
                label: const Text(
                  "Logout",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xff6C3BFF),
        ),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}
