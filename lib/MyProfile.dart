import 'dart:io';
import 'dart:math';
import 'package:blood_donner/LoginScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MyProfile extends StatefulWidget {
  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> {
  String _name = '';
  String _email = '';
  String _phone = '';
  String _bloodGroup = '';
  String _district = '';
  bool _isLoading = true;
  bool _isDeleting = false;
  bool _isEditing = false;
  bool _isSaving = false;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String? _selectedDistrict;

  final List<String> _districts = [
    'Thiruvananthapuram',
    'Kollam',
    'Pathanamthitta',
    'Alappuzha',
    'Kottayam',
    'Idukki',
    'Ernakulam',
    'Thrissur',
    'Palakkad',
    'Malappuram',
    'Kozhikode',
    'Wayanad',
    'Kannur',
    'Kasaragod',
  ];


  void _showDeleteAccountDialog() {
    showDialog(context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28,),
              SizedBox(width: 8,),
              Text('Delete Account?',
                style: TextStyle(
                    fontFamily: 'FugazOne',
                    fontSize: 20,
                    color: Colors.red
                ),),
            ],
          ),
          content: Text(
            'Are you sure want to permanently delete your profile and donor data, This action cannot be undone. ',
            style: TextStyle(fontSize: 16),),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('Cancel', style: TextStyle(
                  color: Colors.grey,
                  fontFamily: 'FugazOne'
              ),),),
            ElevatedButton(onPressed: () {
              Navigator.of(dialogContext).pop();
              _deleteAccount();
            },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text('Delete'),
            ),
          ],
        );
      },
    );
  }
    Future<void> _deleteAccount() async{
      User? currentUser = FirebaseAuth.instance.currentUser;
      if(currentUser == null)return;
      setState(() {
        _isDeleting = true;
      });

      try {
        await FirebaseFirestore.instance
            .collection('user')
            .doc(currentUser.uid)
            .delete();
        await currentUser.delete();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Account deleted Successfully'),
                backgroundColor: Colors.green,));
          Navigator.pushAndRemoveUntil(
              context, MaterialPageRoute(builder: (context) => LoginScreen()), (
              route) => false);
        }
      }
      on FirebaseAuthException catch (e){
        if (mounted){
          setState(() {
            _isDeleting =false;
          });
      String msg = e.code == 'requires-recent-login'
        ? 'Security check : Please logout and login again before deleting your account'
          :'Failed to delete account : ${e.message}';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),backgroundColor: Colors.red,),);
      }
      }
      catch (e){
        if (mounted){
          setState(() {
            _isDeleting =false;
          });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error deleting account : $e'),backgroundColor: Colors.red,),);
        }
      }
    }
  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }
  void dispose(){
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserData() async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('user')
          .doc(currentUser.uid)
          .get();

      if (userDoc.exists && mounted) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        setState(() {
          _name = data['name'] ?? 'Not set';
          _email = data['email'] ?? currentUser.email ?? 'Not set';
          _phone = data['phone'] ?? 'Not set';
          _bloodGroup = data['bloodGroup'] ?? 'Not set';
          _district = data['district'] ?? 'Not set';
          _nameController.text = _name;
          _phoneController.text = _phone;
          _selectedDistrict = _districts.contains(_district) ? _district : null;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading profile:$e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveProfile() async {
    final newName = _nameController.text.trim();
    final newPhone = _phoneController.text.trim();

    if (newName.isEmpty || newPhone.length != 10 || _selectedDistrict == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a valid name, 10 digit phone & district'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    setState(() => _isSaving= true);
        try {
      await FirebaseFirestore.instance
          .collection('user')
          .doc(currentUser.uid)
          .update({
            'name': newName,
            'phone': newPhone,
            'district': _selectedDistrict,
          });
      if (mounted) {
        setState(() {
          _name = newName;
          _phone = newPhone;
          _district = _selectedDistrict!;
          _isSaving = false;
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Update failed : $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildProfileRow(IconData icon, String label, String value) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.red, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.red, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 17,
                    fontFamily: 'FugazOne',
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      appBar: AppBar(
        title: Text('My Profile', style: TextStyle(fontFamily: 'FugazOne')),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() {
                if(_isEditing){
                  _nameController.text = _name;
                  _phoneController.text = _phone;
                  _selectedDistrict= _districts.contains(_district)? _district : null;
                }
                _isEditing = !_isEditing;
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.red))
            : SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 15),
                    Center(
                      child: Text(
                        'About Me',
                        style: TextStyle(
                          fontFamily: 'FugazOne',
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ),
                    SizedBox(height: 25),
                    CircleAvatar(
                      radius: 50,
                      child: Icon(Icons.person, color: Colors.white, size: 70),
                    ),
                    SizedBox(height: 15),
                    if (!_isEditing) ...[
                      Text(
                        _name,
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 25,
                          fontFamily: 'FugazOne',
                        ),
                      ),
                      SizedBox(height: 20),
                      _buildProfileRow(
                        Icons.bloodtype,
                        'Blood Group',
                        _bloodGroup,
                      ),
                      _buildProfileRow(Icons.email, 'Email Address', _email),
                      _buildProfileRow(Icons.phone, 'Phone Number', _phone),
                      _buildProfileRow(
                        Icons.location_city,
                        'District',
                        _district,
                      ),
                      SizedBox(height: 25,),
                      Padding(padding: EdgeInsets.symmetric(horizontal: 24),child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(onPressed: _isDeleting ? null : _showDeleteAccountDialog,icon: Icon(Icons.delete_forever,color: Colors.red,),label: _isDeleting ? SizedBox(height: 20,width: 20, child: CircularProgressIndicator(color: Colors.red,strokeWidth: 2,)): Text('DELETE ACCOUNT',style: TextStyle(fontFamily: 'FugazOne',fontSize: 16,color: Colors.red),),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color:Colors.red,width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                      ),),
                      ),
                    ] else ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            TextField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                labelText: 'Full Name',
                                prefixIcon: Icon(
                                  Icons.person,
                                  color: Colors.red,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                            ),
                            SizedBox(height: 15),
                            TextField(
                              maxLength: 10,
                              keyboardType: TextInputType.number,
                              controller: _phoneController,
                              decoration: InputDecoration(
                                labelText: 'Phone Number',
                                prefixIcon: Icon(
                                  Icons.phone,
                                  color: Colors.red,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                            ),
                            SizedBox(height: 15),
                            DropdownButtonFormField<String>(
                              value: _selectedDistrict,
                              decoration: InputDecoration(
                                labelText: 'District',
                                prefixIcon: Icon(
                                  Icons.location_city,
                                  color: Colors.red,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              items: _districts
                                  .map(
                                    (d) => DropdownMenuItem(
                                      value: d,
                                      child: Text(d),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) =>
                                  setState(() => _selectedDistrict = val),
                            ),

                            SizedBox(height: 25),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _isSaving ? null : _saveProfile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                                child: _isSaving
                                    ? CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                    : Text(
                                        'SAVE CHANGES',
                                        style: TextStyle(
                                          fontFamily: 'FugazOne',
                                          fontSize: 18,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 25),
                  ],
                ),
              ),
      ),
    );
  }
}
