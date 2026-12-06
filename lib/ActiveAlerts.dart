import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:blood_donner/AlertDetails.dart';

class ActiveAlerts extends StatefulWidget {
  const ActiveAlerts({super.key});

  @override
  State<ActiveAlerts> createState() => _ActiveAlertsState();
}

class _ActiveAlertsState extends State<ActiveAlerts> {
  String? _userBloodGroup;
  String? _userDistrict;
  bool _isEligible = true;
  bool _isLoadingProfile = true;
  final Set<String> _dismissedRequestIds = {};

  @override
  void initState() {
    super.initState();
    _loadDonorDetails();
  }

  Future<void> _loadDonorDetails() async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('user')
            .doc(currentUser.uid)
            .get();

        if (userDoc.exists && mounted) {
          Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
          bool available = data['isAvailable'] ?? true;
          Timestamp? lastDonation = data['lastDonationDate'];
          if (lastDonation != null) {
            int daysPassed = DateTime.now()
                .difference(lastDonation.toDate())
                .inDays;
            if (daysPassed < 90) {
              available = false;
            }
          }

          setState(() {
            _userBloodGroup = data['bloodGroup'];
            _userDistrict = data['district'];
            _isEligible = available;
            _isLoadingProfile = false;
          });
        }
      } catch (e) {
        debugPrint('Error loading donor profile :$e');
        if (mounted) {
          setState(() {
            _isLoadingProfile = false;
          });
        }
      }
    }
  }

  Future<void> _acceptAlert(String docId) async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    DocumentReference docRef = FirebaseFirestore.instance
        .collection('requests')
        .doc(docId);
    try {
      await FirebaseFirestore.instance.runTransaction(((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(docRef);
        if (!snapshot.exists) return;
        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
        int requiredUnits = data['units'] ?? 1;
        List<dynamic> acceptedList = List.from(data['acceptedBy'] ?? []);

        if (acceptedList.contains(currentUser.uid) ||
            acceptedList.length >= requiredUnits) {
          return;
        }
        acceptedList.add(currentUser.uid);

        String newStatus = acceptedList.length >= requiredUnits
            ? 'accepted'
            : 'pending';
        transaction.update(docRef, {
          'acceptedBy': acceptedList,
          'status': newStatus,
        });
      }));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request Accepted! Thank you'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to accept request : $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Active Alerts',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'FugazOne',
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: _isLoadingProfile
            ? const Center(child: CircularProgressIndicator(color: Colors.red))
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 25,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 25),
                      Center(
                        child: Text(
                          'Emergency Alert!',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'FugazOne',
                            fontSize: 30,
                          ),
                        ),
                      ),
                      SizedBox(height: 10),

                      if (_userBloodGroup != null && _userDistrict != null)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Showing $_userBloodGroup requests in $_userDistrict',
                              style: TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),

                      if (!_isEligible)
                        Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Text(
                              'Your donor alerts are currently paused or you are in 90 days cooldown',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.orange,
                                fontSize: 16,
                                fontFamily: 'FugazOne',
                              ),
                            ),
                          ),
                        )
                      else...[
                        SizedBox(height: 15),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('requests')
                            .where('bloodGroup', isEqualTo: _userBloodGroup)
                            .where('district', isEqualTo: _userDistrict)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20.0),
                                child: CircularProgressIndicator(
                                  color: Colors.red,
                                ),
                              ),
                            );
                          }
                          if (snapshot.hasError) {
                            return Center(
                              child: Text(
                                'Error loading alerts : ${snapshot.error}',
                              ),
                            );
                          }
                          final docs = snapshot.data?.docs ?? [];
                          final filteredDocs = docs.where((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            final String docId = doc.id;
                            final String? currentUid =
                                FirebaseAuth.instance.currentUser?.uid;
                            final String requesterId =
                                data['requesterId'] ?? '';
                            final String status = data['status'] ?? 'pending';
                            final List<dynamic> acceptedList =
                                data['acceptedBy'] ?? [];

                            if (requesterId == currentUid) return false;
                            if (_dismissedRequestIds.contains(docId)) {
                              return false;
                            }
                            if (acceptedList.contains(currentUid)) return true;
                            if (status == 'pending') return true;
                            return false;
                          }).toList();

                          if (filteredDocs.isEmpty) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 40),
                                child: Text(
                                  'No Emergency alerts for your blood group in your district right now.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontFamily: 'FugazOne',
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            );
                          }
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: filteredDocs.length,
                            itemBuilder: (BuildContext context, int index) {
                              final doc = filteredDocs[index];
                              final String? currentUid =
                                  FirebaseAuth.instance.currentUser?.uid;
                              final data = doc.data() as Map<String, dynamic>;
                              final List<dynamic> acceptedList =
                                  data['acceptedBy'] ?? [];
                              final int requiredUnits = data['units'] ?? 1;
                              final int remainingUnits =
                                  requiredUnits - acceptedList.length;
                              final bool isAccepted = acceptedList.contains(
                                currentUid,
                              );
                              final Map<String, dynamic> alertDetailsMap = {
                                ...data,
                                'requestId': doc.id,
                                'PatientName': data['patientName'] ?? '',
                                'BloodGroup': data['bloodGroup'] ?? '',
                                'HospitalName': data['hospitalName'] ?? '',
                                'Place': data['location'] ?? '',
                                'District': data['district'] ?? '',
                                'Units': requiredUnits.toString(),
                                'Date': data['neededDate'] ?? '',
                                'BystanderName': data['bystanderName'] ?? '',
                                'PhoneNumber': data['phone'] ?? '',
                                'isAccepted': isAccepted,
                              };

                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AlertDetails(
                                        alertData: alertDetailsMap,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  margin: EdgeInsets.only(bottom: 15),
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(25),
                                    border: Border.all(
                                      color: isAccepted
                                          ? Colors.green
                                          : Colors.red,
                                      width: 2,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Alert.! (${data['bloodGroup'] ?? ''})',
                                              style: TextStyle(
                                                color: isAccepted
                                                    ? Colors.green
                                                    : Colors.red,
                                                fontSize: 22,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            Text(
                                              data['patientName'] ?? '',
                                              style: TextStyle(
                                                color: Colors.red,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20,
                                                fontFamily: 'FugazOne',
                                              ),
                                            ),
                                            Text(
                                              data['hospitalName'] ?? '',
                                              style: TextStyle(
                                                color: Colors.red,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                                fontFamily: 'FugazOne',
                                              ),
                                            ),
                                            Text(
                                              data['location'] ?? '',
                                              style: TextStyle(
                                                color: Colors.red,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                                fontFamily: 'FugazOne',
                                              ),
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              isAccepted
                                                  ? 'Units : ${acceptedList.length}/$requiredUnits Confirmed'
                                                  : 'Needed : $remainingUnits of $requiredUnits Units',
                                              style: TextStyle(
                                                color: isAccepted
                                                    ? Colors.green
                                                    : Colors.orange,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      if (!isAccepted)
                                        Row(
                                          children: [
                                            IconButton(
                                              iconSize: 30,
                                              onPressed: () {
                                                setState(() {
                                                  _dismissedRequestIds.add(
                                                    doc.id,
                                                  );
                                                });
                                              },
                                              icon: const Icon(
                                                Icons.cancel,
                                                color: Colors.red,
                                              ),
                                            ),
                                            IconButton(
                                              iconSize: 30,
                                              onPressed: () {
                                                _acceptAlert(doc.id);
                                              },
                                              icon: const Icon(
                                                Icons.check_circle,
                                                color: Colors.green,
                                              ),
                                            ),
                                          ],
                                        )
                                      else
                                        const Text(
                                          'Accepted',
                                          style: TextStyle(
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
]
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
