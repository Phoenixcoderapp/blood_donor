
import 'package:blood_donner/ActiveAlerts.dart';
import 'package:blood_donner/FindDonor.dart';
import 'package:blood_donner/History.dart';
import 'package:blood_donner/LoginScreen.dart';
import 'package:blood_donner/MyProfile.dart';
import 'package:blood_donner/Requests.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = 'Donor';
  bool _isReadyToDonate = true;
  bool _isInCooldown = false;
  int _coolDownDaysLeft = 90;

  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try
      {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection(
          'user').doc(currentUser.uid).get();

      if (userDoc.exists && mounted) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        bool available = data['isAvailable'] ?? true;
        Timestamp? lastDonation = data['lastDonationDate'];
        bool cooldownActive = false;
        int daysLeft = 0;
        if (lastDonation != null) {
          DateTime lastDate = lastDonation.toDate();
          int daysPassed = DateTime
              .now()
              .difference(lastDate)
              .inDays;
          if (daysPassed < 90) {
            cooldownActive = true;
            daysLeft = 90 - daysPassed;
            available = false;
          }
        }
        setState(() {
          _userName = data['name'] ?? 'Donor';
          _isInCooldown = cooldownActive;
          _coolDownDaysLeft = daysLeft;
          _isReadyToDonate = available;
        });
      }
    }
    catch (e) {
    debugPrint('Error fetching user data : $e');
    }
  }
}
Future<void> _upateAvailability(bool newValue)async {
  User? currentuser = FirebaseAuth.instance.currentUser;
  if (currentuser != null) {
    await FirebaseFirestore.instance
        .collection('user')
        .doc(currentuser.uid)
        .update({'isAvailable': newValue});
  }
}
  void _showTimedAlert(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        Future.delayed(Duration(seconds: 2), () {
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop();
          }
        });
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          title: Row(
            children: [
              Icon(Icons.hourglass_bottom, color: Colors.orange),
              SizedBox(width: 8),
              Text(
                'Cool Down Active',
                style: TextStyle(
                  fontFamily: 'FugazOne',
                  color: Colors.orange,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Text(message, style: TextStyle(fontSize: 16)),
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          title: Row(
            children: [
              Icon(Icons.logout, color: Colors.red),
              SizedBox(width: 8),
              Text(
                'Confirm Logout',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: "FugazOne",
                  color: Colors.red,
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure want to Logout',
            style: TextStyle(fontSize: 18),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'FugazOne',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await FirebaseAuth.instance.signOut();
                if(context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => LoginScreen()),
                    ((route) => false),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMenuCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: color.withOpacity(0.4), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade50,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, size: 32, color: color),
            ),
            SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'FugazOne',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenwidth = MediaQuery.of(context).size.width;
    int gridColumns = screenwidth > 800 ? 4 : (screenwidth > 500 ? 3 : 2);
    // TODO: implement build
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () {
              _showLogoutDialog(context);
            },
            icon: Icon(Icons.logout_outlined, color: Colors.white),
            tooltip: 'LOGOUT',
          ),
        ],
        title: Text('Hi $_userName', style: TextStyle(fontFamily: 'FugazOne')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Are you ready for Donate.?',
                      style: TextStyle(
                        color: Colors.red,
                        fontFamily: 'FugazOne',
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  CupertinoSwitch(
                    value: _isReadyToDonate,
                    activeTrackColor: Colors.green,
                    inactiveTrackColor: Colors.grey,
                    onChanged: (bool newValue) {
                      if (_isInCooldown) {
                        _showTimedAlert(
                          context,
                          'You can Donate Blood after $_coolDownDaysLeft days',
                        );
                        return;
                      }

                      setState(() {
                        _isReadyToDonate = newValue;
                      });
                      _upateAvailability(newValue);
                    },
                  ),
                ],
              ),
              SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  // color: _isInCooldown
                  //     ? Colors.orange
                  //     : (_isReadyToDonate ? Colors.green : Colors.grey),
                  borderRadius: BorderRadius.circular(20),
                  border: BoxBorder.all(
                    color: _isInCooldown
                        ? Colors.orange
                        : (_isReadyToDonate ? Colors.green : Colors.grey),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isInCooldown
                          ? Icons.hourglass_bottom
                          : (_isReadyToDonate
                                ? Icons.verified_user
                                : Icons.pause_circle_filled),
                      color: _isInCooldown
                          ? Colors.orange
                          : (_isReadyToDonate ? Colors.green : Colors.grey),
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isInCooldown
                                ? 'Cooldown : $_coolDownDaysLeft days Left'
                                : _isReadyToDonate
                                ? 'Eligible to Donate'
                                : 'Donor Alert Paused',
                            style: TextStyle(
                              fontFamily: 'FugazOne',
                              fontSize: 15,
                              color: _isInCooldown
                                  ? Colors.orange
                                  : _isReadyToDonate
                                  ? Colors.green
                                  : Colors.grey,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            _isInCooldown
                                ? '90 days recovery period active after donation'
                                : _isReadyToDonate
                                ? 'Ready to receive Emergency alerts'
                                : 'Turn ON the switch to receive Emergency alerts',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'FugazOne',
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),
              GridView.count(
                crossAxisCount: gridColumns,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.05,

                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildMenuCard(
                    title: 'Find A Donor',
                    icon: Icons.search,
                    color: Colors.red,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => FindDonor()),
                      );
                    },
                  ),
                  _buildMenuCard(
                    title: 'Active Alerts',
                    icon: Icons.notifications_active,
                    color: Colors.orange,
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context)=>ActiveAlerts()));
                    },
                  ),
                  _buildMenuCard(
                    title: 'Donation History',
                    icon: Icons.history,
                    color: Colors.green,
                    onTap: () async {
                     await Navigator.push(context, MaterialPageRoute(builder: (context)=> History()),);
                    _fetchUserData();
                     },
                  ),
                  _buildMenuCard(
                    title: 'My Profile',
                    icon: Icons.person,
                    color: Colors.blueAccent,
                    onTap: () async {
                     await Navigator.push(context, MaterialPageRoute(builder: (context)=> MyProfile()),);
                    _fetchUserData();
                      },
                  ),
                  _buildMenuCard(
                    title: 'Requests',
                    icon: Icons.pending,
                    color: Colors.grey,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context)=> Requests()),);
                    },
                  ),
                ],
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
