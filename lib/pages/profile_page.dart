import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool notifications = true;
  bool darkTheme = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Profile",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),

          Stack(
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: Colors.black, width: 4),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.person_outline,
                      size: 60,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -10,
                right: 0,
                child: IconButton(
                  onPressed: () {}, // placeholder
                  icon: const Icon(
                    Icons.add_photo_alternate,
                    size: 40,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
            const Text(
              "John Doe",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
            ),
            const SizedBox(height: 2),
            Text(
              "johndoe@gmail.com",
              style: TextStyle(color: Colors.grey[600]),
            ),

            const SizedBox(height: 16),

            _buildTextField("First name", "John"),
            const SizedBox(height: 10),
            _buildTextField("Last name", "Doe"),
            const SizedBox(height: 10),
            _buildTextField("Email", "johndoe@gmail.com"),
            const SizedBox(height: 10),
            _buildTextField("Password", "********"),

            const SizedBox(height: 12),

            _buildSwitch("Notifications", notifications, (val) {
              setState(() => notifications = val);
            }),
            const SizedBox(height: 8),
            _buildSwitch("Dark Theme", darkTheme, (val) {
              setState(() => darkTheme = val);
            }),

            const SizedBox(height: 24),

            FractionallySizedBox(
              widthFactor: 0.6,
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {},
                  child: const Text(
                    "Save",
                    style: TextStyle(fontSize: 20, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String placeholder) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        TextField(
          enabled: false,
          decoration: InputDecoration(
            hintText: placeholder,
            isDense: true,
            contentPadding:
            const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.black87),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitch(
      String title,
      bool value,
      ValueChanged<bool> onChanged,
      ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.orange,
        ),
      ],
    );
  }
}
