import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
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
            if (isSuccess && context.mounted) {
              Navigator.pop(context);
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
              const SizedBox(width: 8),
              Text(isSuccess ? 'Success' : 'Failed'),
            ],
          ),
          content: Text(message),
        );
      },
    );
  }

  Future<void> handleResetPassword() async {
    String email = _emailController.text.trim();
    if (email.isEmpty) {
      _showTimedAlert(context, 'Enter Your Email ID', false);
      return;
    }
    if (!email.contains('@')) {
      _showTimedAlert(context, 'Enter A valid Email_id', false);
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showTimedAlert(
          context,
          'Password reset link sent your registered Email.Please check your Inbox or Spam folder',
          true,
        );
      }
    } on FirebaseAuthException catch (e) {
    if (mounted){
      setState(() {
        _isLoading = false;
      });
      String errorMessage ='Failed to send reset link';
      if (e.code == 'user-not-found'){
        errorMessage ='No user found with this email address';
      }
      else if(e.code == 'invalid-email')
        {
          errorMessage = 'Please enter a valid email Id';
        }
      _showTimedAlert(context, errorMessage, false);
    }
    }
    catch (e){
      if(mounted){
        setState(() {
          _isLoading = false;
        });
        _showTimedAlert(context, 'Something went wrong : $e', false);
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        // backgroundColor: Colors.red,
        title: Text('Forget Password'),
        // centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Center(
                child: Text(
                  'Forget Password.?',
                  style: TextStyle(
                    color: Colors.red,
                    fontFamily: 'FugazOne',
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 5),
              Center(
                child: Text(
                  'Enter your Email Id to recover password',
                  style: TextStyle(
                    color: Colors.grey,
                    fontFamily: 'FugazOne',
                    fontSize: 18,
                  ),
                ),
              ),
              SizedBox(height: 25),
              Text(
                'Email_Id',
                style: TextStyle(
                  color: Colors.red,
                  fontFamily: 'FugazOne',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'example@email.com',
                  hintStyle: TextStyle(
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                  prefixIcon: Icon(Icons.email_outlined, color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Text(
                '*Enter your registered Email_id to recover your Password.!',
                style: TextStyle(
                  color: Colors.red,
                  fontStyle: FontStyle.italic,
                ),
              ),
              SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : () {
                    handleResetPassword();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 3,
                  ),
                  child: _isLoading ? CircularProgressIndicator(color: Colors.white,) :
                  Text(
                    'Send Reset Link',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'FugazOne',
                      fontSize: 18,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
