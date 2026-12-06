import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FindDonor extends StatefulWidget {
  const FindDonor({super.key});
  @override
  State<FindDonor> createState() => _FindDonorState();
}

class _FindDonorState extends State<FindDonor> {
  TextEditingController _patientNameController = TextEditingController();
  TextEditingController _bystanderNameController = TextEditingController();
  TextEditingController _phoneNumberController = TextEditingController();
  TextEditingController _unitNumberController = TextEditingController();
  TextEditingController _hospitalNameController = TextEditingController();
  TextEditingController _locationController = TextEditingController();
  TextEditingController _dateController =TextEditingController();
  bool _isLoading = false;

  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  String? _selectedBloodGroup;

  final List<String> _district = [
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
  String? _selectedDistrict;

  @override
  void dispose() {
    _patientNameController.dispose();
    _bystanderNameController.dispose();
    _phoneNumberController.dispose();
    _unitNumberController.dispose();
    _hospitalNameController.dispose();
    _locationController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _showTimedAlert(BuildContext context, String message, bool isSuccess) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        Future.delayed(Duration(seconds: 2),(){
          if(dialogContext.mounted){
            Navigator.of(dialogContext).pop();
            if(isSuccess && context.mounted){
              Navigator.of(context).pop();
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
              Text(isSuccess ? 'Success' : 'Request Failed'),
            ],
          ),
          content: Text(message),
        );
      },
    );
  }
Future  _selectDate(BuildContext context) async {
final DateTime? pickDate = await showDatePicker(context: context,
    initialDate: DateTime.now() ,firstDate : DateTime.now(), lastDate: DateTime(2030));
if(pickDate != null)
  {
    setState(() {
      _dateController.text ='${pickDate.day}/${pickDate.month}/${pickDate.year}';
    });
  }
}

  Future<void> handleRegister() async {
    final name = _patientNameController.text.trim();
    final units = _unitNumberController.text.trim();
    final bystander = _bystanderNameController.text.trim();
    final phone = _phoneNumberController.text.trim();
    final hospital = _hospitalNameController.text.trim();
    final location = _locationController.text.trim();
    final date = _dateController.text.trim();


    if (name.isEmpty ||
        units.isEmpty ||
        bystander.isEmpty ||
        phone.isEmpty ||
        hospital.isEmpty ||
        location.isEmpty ||
        date.isEmpty ||
        _selectedBloodGroup == null ||
        _selectedDistrict == null) {
      _showTimedAlert(context, 'Please fill all the fields', false);
      return;
    }
    if (phone.length != 10) {
      _showTimedAlert(context, 'Enter a 10 digit valid phone number', false);
      return;
    }
    int parsedUnits = int.tryParse(units) ?? 0;
    if ((int.tryParse(units)??0)<=0){
      _showTimedAlert(context, 'Enter a valid unit number', false);
      return;
    }
    User? currentUser = FirebaseAuth.instance.currentUser;
    if(currentUser== null){
      _showTimedAlert(context, 'User not logged in', false);
      return;
    }
    setState(() {
      _isLoading= true;
    });
    try
        {
          DocumentReference docRef = FirebaseFirestore.instance.collection('requests').doc();
          await docRef.set({'requestId':docRef.id,
          'requesterId':currentUser.uid,
          'patientName':name,
          'bloodGroup':_selectedBloodGroup,
          'units':parsedUnits,
            'neededDate':date,
            'district':_selectedDistrict,
            'bystanderName':bystander,
            'phone':phone,
            'hospitalName':hospital,
            'location':location,
            'status':'pending',
            'acceptedBy':[],
            'createdAt':FieldValue.serverTimestamp(),
          });
          if(mounted){
            setState(() {
              _isLoading=false;
            });
            _showTimedAlert(context, 'Your Request is submitted', true);
          }
        }catch(e){
      if(mounted){
        setState(() {
          _isLoading= false;
        });
        _showTimedAlert(context, 'Failed to submit request:$e', false);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        title: Text(
          'Find A Donor',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'FugazOne',
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 25),
              Center(
                child: Text(
                  'Find A Donor',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 25,
                    fontFamily: 'FugazOne',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 8),
              Center(
                child: Text(
                  'Fill up the whole fields and send a request',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 18,
                    fontFamily: 'FugazOne',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Patient Name/ID',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                  fontFamily: 'FugazOne',
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              TextField(
                controller: _patientNameController,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.person, color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  hintText: 'Patient Name/ID',
                  hintStyle: TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Select Blood Group',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                  fontFamily: 'FugazOne',
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              DropdownButtonFormField(
                initialValue: _selectedBloodGroup,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.bloodtype, color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  hintText: 'Select blood group you need',
                  hintStyle: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey,
                  ),
                ),
                items: _bloodGroups.map((group) {
                  return DropdownMenuItem(
                    child: Text(
                      group,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'FugazOne',
                        color: Colors.red,
                      ),
                    ),
                    value: group,
                  );
                }).toList(),
                onChanged: (newBloodgroup) {
                  setState(() {
                    _selectedBloodGroup = newBloodgroup;
                  });
                },
              ),
              SizedBox(height: 20),
              Text(
                'Number of Units',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                  fontFamily: 'FugazOne',
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              TextField(
                controller: _unitNumberController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 2,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.bloodtype, color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  hintText: 'Number of units you needed',
                  hintStyle: TextStyle(fontStyle: FontStyle.italic),
                  counterText: '',
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Date of Blood Needed',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                  fontFamily: 'FugazOne',
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              TextField(
                readOnly: true,
                controller: _dateController,
                keyboardType: TextInputType.datetime,
                onTap: ()=> _selectDate(context),
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.calendar_month, color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  hintText: 'Date of Blood needed',
                  hintStyle: TextStyle(fontStyle: FontStyle.italic),
                  counterText: '',
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Select District',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                  fontFamily: 'FugazOne',
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              DropdownButtonFormField(
                initialValue: _selectedDistrict,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.location_city, color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  hintText: 'Select District',
                  hintStyle: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey,
                  ),
                ),
                items: _district.map((group) {
                  return DropdownMenuItem(
                    child: Text(
                      group,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'FugazOne',
                        color: Colors.red,
                      ),
                    ),
                    value: group,
                  );
                }).toList(),
                onChanged: (newDistrict) {
                  setState(() {
                    _selectedDistrict = newDistrict;
                  });
                },
              ),
              SizedBox(height: 20),
              Text(
                'Bystander Name',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                  fontFamily: 'FugazOne',
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              TextField(
                controller: _bystanderNameController,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.people, color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  hintText: 'Bystander Name',
                  hintStyle: TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Phone Number',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                  fontFamily: 'FugazOne',
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              TextField(
                controller: _phoneNumberController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 10,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.phone_android, color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  hintText: 'Phone Number',
                  hintStyle: TextStyle(fontStyle: FontStyle.italic),
                  counterText: '',
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Hospital Name',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                  fontFamily: 'FugazOne',
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              TextField(
                controller: _hospitalNameController,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.local_hospital, color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  hintText: 'Hospital Name',
                  hintStyle: TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Location',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                  fontFamily: 'FugazOne',
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              TextField(
                controller: _locationController,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.map, color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  hintText: 'Hospital Location',
                  hintStyle: TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
              SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null: () {
                    handleRegister();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 3,
                  ),
                  child: _isLoading ? CircularProgressIndicator(color: Colors.white,):Text(
                    'SEND REQUEST',
                    style: TextStyle(
                      fontFamily: 'FugazOne',
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
