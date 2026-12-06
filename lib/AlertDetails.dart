import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AlertDetails extends StatelessWidget {
  final Map<String, dynamic> alertData;

  const AlertDetails({super.key, required this.alertData});

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Widget _buildDetailRow(
      String label,
      String value, {
        Color color = Colors.blue,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontFamily: 'FugazOne',
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              ': $value',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
                fontFamily: 'FugazOne',
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAccepted = alertData['isAccepted'] == true;
    final String phoneNumber = alertData['PhoneNumber'] ?? '';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('Emergency!'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Center(
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(width: 2, color: Colors.red),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),
                  const Text(
                    'Alert Details',
                    style: TextStyle(
                      color: Colors.red,
                      fontFamily: 'FugazOne',
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 25),
                  _buildDetailRow(
                    'Patient Name',
                    '${alertData['PatientName']}',
                    color: Colors.red,
                  ),
                  _buildDetailRow('Blood Group', '${alertData['BloodGroup']}'),
                  _buildDetailRow('Number of Units', '${alertData['Units']}'),
                  _buildDetailRow('Required Date', '${alertData['Date']}'),
                  _buildDetailRow('District', '${alertData['District']}'),
                  _buildDetailRow(
                    'Bystander Name',
                    '${alertData['BystanderName']}',
                  ),
                  _buildDetailRow(
                    'Phone Number',
                    isAccepted ? phoneNumber : 'Hidden (Accept alert to view)',
                    color: isAccepted ? Colors.green : Colors.grey,
                  ),
                  _buildDetailRow(
                    'Hospital Name',
                    '${alertData['HospitalName']}',
                  ),
                  _buildDetailRow('Location', '${alertData['Place']}'),
                  const SizedBox(height: 30),
                  if (isAccepted)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => _makePhoneCall(phoneNumber),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.call, color: Colors.white),
                            SizedBox(width: 15),
                            Text(
                              'Call Bystander',
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: 'FugazOne',
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.lock_outline, color: Colors.orange),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Go back and tap the green check icon to accept this request and unlock the contact number',
                              style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}