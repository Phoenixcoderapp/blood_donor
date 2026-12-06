import 'package:blood_donner/LoginScreen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ChangePassword extends StatefulWidget {
  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showTimedAlert(BuildContext context, String message, bool isSuccess) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        Future.delayed(Duration(seconds: 2), () {
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop();
            if (isSuccess) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
                ((route) => false),
              );
            }
          }
        });
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          title: Row(
            children: [
              Icon(
                isSuccess ? Icons.check_circle : Icons.error,
                color: isSuccess ? Colors.green : Colors.red,
              ),
              SizedBox(width: 8),
              Text(isSuccess ? 'Success' : 'Failed'),
            ],
          ),
          content: Text(message),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        title: Text(
          'Change Password',
          style: TextStyle(
            fontFamily: 'FugazOne',
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 15),
                Text(
                  'Change Password.?',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'FugazOne',
                    fontSize: 24,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Create a new password.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                    fontFamily: 'FugazOne',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'New Password',
                  style: TextStyle(
                    color: Colors.red,
                    fontFamily: 'FugazOne',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: _newPasswordController,
                  obscureText: !_isPasswordVisible,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(color: Colors.grey, width: 2),
                    ),
                    hintText: 'New Password',
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Password must contain.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                    fontFamily: 'FugazOne',
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'At least 8 Characters',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                    fontFamily: 'FugazOne',
                    fontStyle: FontStyle.italic,
                  ),
                ),
                Text(
                  'Alphabets(A-Z) and (a-z)',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                    fontFamily: 'FugazOne',
                    fontStyle: FontStyle.italic,
                  ),
                ),
                Text(
                  'At least one Special Character',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                    fontFamily: 'FugazOne',
                    fontStyle: FontStyle.italic,
                  ),
                ),
                Text(
                  'At least one Number(0-9)',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                    fontFamily: 'FugazOne',
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Confirm Password',
                  style: TextStyle(
                    color: Colors.red,
                    fontFamily: 'FugazOne',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: _confirmPasswordController,
                  obscureText: !_isConfirmPasswordVisible,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isConfirmPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _isConfirmPasswordVisible =
                              !_isConfirmPasswordVisible;
                        });
                      },
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(color: Colors.grey, width: 2),
                    ),
                    hintText: 'Confirm Password',
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),

                SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      String newPass = _newPasswordController.text.trim();
                      String conPass = _confirmPasswordController.text.trim();

                      if (newPass.isEmpty) {
                        _showTimedAlert(
                          context,
                          'Please enter a new Password',
                          false,
                        );
                      } else if (newPass.length < 8) {
                        _showTimedAlert(
                          context,
                          'Password must contain at least 8 characters',
                          false,
                        );
                      } else if (!RegExp(r'[A-Z]').hasMatch(newPass)) {
                        _showTimedAlert(
                          context,
                          'Password must contain at least one uppercase letter(A-Z)',
                          false,
                        );
                      } else if (!RegExp(r'[a-z]').hasMatch(newPass)) {
                        _showTimedAlert(
                          context,
                          'Password must contain at least one lowercase letter(a-z)',
                          false,
                        );
                      } else if (!RegExp(r'[0-9]').hasMatch(newPass)) {
                        _showTimedAlert(
                          context,
                          'Password must contain at least one number(0-9)',
                          false,
                        );
                      } else if (!RegExp(
                        r'[!@#\$&*~%^()_+\-=\[\]{};:"\\|,.<>\/?]',
                      ).hasMatch(newPass)) {
                        _showTimedAlert(
                          context,
                          'Password must contain at least one special character',
                          false,
                        );
                      } else if (conPass.isEmpty) {
                        _showTimedAlert(
                          context,
                          'Please confirm your password',
                          false,
                        );
                      } else if (conPass != newPass) {
                        _showTimedAlert(
                          context,
                          'Password is not matching',
                          false,
                        );
                      } else {
                        _showTimedAlert(
                          context,
                          'Your password changed Successfully',
                          true,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 3,
                    ),
                    child: Text(
                      'SUBMIT',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'FugazOne',
                        fontSize: 25,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
