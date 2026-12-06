import 'package:flutter/material.dart';
import 'package:blood_donner/ChangePassword.dart';
import 'package:flutter/services.dart';

class Otpscreen extends StatefulWidget {
  State<Otpscreen> createState() => _OtpscreenState();
}

class _OtpscreenState extends State<Otpscreen> {
  final TextEditingController _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _showTimedAlert(BuildContext context, String message, bool isSuccess, bool isError) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        Future.delayed(Duration(seconds: 2), () {
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop();
            if (isSuccess) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ChangePassword()),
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
                isSuccess ? Icons.check_circle : (isError ? Icons.error : Icons.info),
                color: isSuccess ? Colors.green : (isError ? Colors.red : Colors.blue),
              ),
              const SizedBox(width: 8),
              Text(isSuccess ? 'Success' : 'Alert'),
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
      appBar: AppBar(title: Text('OTP Validation')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 30),
              Text(
                'Enter the verification code',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'FugazOne',
                  fontSize: 25,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Enter the verification code to reset your password',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  fontFamily: 'FugazOne',
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 6,
                decoration: InputDecoration(
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(width: 2),
                  ),
                  hintText: '******',
                  counterText: '',
                ),
                style: TextStyle(
                  letterSpacing: 8,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    String otp = _otpController.text.trim();
                    if (otp.isEmpty) {
                      _showTimedAlert(
                        context,
                        'Please enter a valid OTP',
                        false,true,
                      );
                    } else if (otp.length < 6) {
                      _showTimedAlert(
                        context,
                        'Enter a valid 6 digit OTP',
                        false,true,
                      );
                    } else {
                      _showTimedAlert(context, 'OTP Validation Success',true, false);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('SUBMIT'),
                ),
              ),
              SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive OTP.?",
                    style: TextStyle(color: Colors.grey),
                  ),
                  TextButton(
                    onPressed: () {
                      _otpController.clear();
                      _showTimedAlert(
                        context,
                        'New OTP send to your registered Email_id',
                        false,false
                      );
                    },
                    child: Text(
                      'Resend OTP.',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
