import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class History extends StatefulWidget {
  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  Future<void> _markedAsDonated(String requestId) async {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    try {
      WriteBatch batch = FirebaseFirestore.instance.batch();
      DocumentReference userRef = FirebaseFirestore.instance
          .collection('user')
          .doc(currentUser.uid);
      batch.update(userRef, {
        'lastDonationDate': FieldValue.serverTimestamp(),
        'isAvailable': false,
      });
      DocumentReference reqRef = FirebaseFirestore.instance
          .collection('requests')
          .doc(requestId);
      batch.update(reqRef, {
        'completedBy': FieldValue.arrayUnion([currentUser.uid]),
      });

      await batch.commit();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Donation Recorded! 90-days recovery cooldown is now activated',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update donation :$e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _confirmDonationDialog(String requestId, String patientName) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          title: const Text(
            'Confirm Donation',
            style: TextStyle(
              fontFamily: 'FugazOne',
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Have you completed donating blood for $patientName ? This will activate your 90 days recovery cooldown',
            style: const TextStyle(fontSize: 16),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey, fontFamily: 'FugazOne'),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _markedAsDonated(requestId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('Yes! Donated'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? currentUid = FirebaseAuth.instance.currentUser?.uid;
    // TODO: implement build
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Donation History',
          ),
        ),

      body: SafeArea(child: currentUid == null
      ? const Center(
        child: Text('Please Login to view history'),
      ) : StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('requests').where('acceptedBy',arrayContains: currentUid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting){
            return const Center(
              child: CircularProgressIndicator(color: Colors.green,),
            );
          } 
          if (snapshot.hasError){
            return Center(
              child: Text('Error loading history : ${snapshot.error}'),
            );
          }
          final docs = snapshot.data?.docs??[];
          if (docs.isEmpty){
            return const Center(
              child: Padding(padding: EdgeInsets.all(24.0),
              child: Text('No donation history yet.\n Accepted requests will appear here',textAlign: TextAlign.center,style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
                fontFamily: 'FugazOne'
              ),),),
            );
          }

          return ListView.builder(padding:  EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),
          itemCount: docs.length
          ,itemBuilder: (context,index){
            final doc =docs[index];
                final data = doc.data() as Map<String,dynamic>;
                final List<dynamic> completedList = data['completedBy'] ?? [];
                final bool isDonated = completedList.contains(currentUid);
          return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: isDonated ? Colors.green : Colors.orange,
                width: 2),

                boxShadow: [
                  BoxShadow(
                color: Colors.grey.shade100,
                blurRadius: 6,
                offset: const Offset(0, 3),
                ),
                ],
                ),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(data['patientName'] ?? 'Patient',
                style: const TextStyle(
                color: Colors.red,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'FugazOne',
                ),),
                Container(
                padding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
                ),
                decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(15),
                ),
                child: Text(data['bloodGroup']?? '',
                style: const TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontFamily: 'FugazOne',fontSize: 16),),
                ),
                ],
                ),
                const SizedBox(height: 8,),
                Text('Hospital : ${data['hospitalName'] ?? '' },${data['location']?? ''}',
                style: const TextStyle(
                color: Colors.blue,
                fontSize: 15,
                fontFamily: 'FugazOne',
                fontWeight: FontWeight.bold
                ),),
                const SizedBox(height: 4,),
                Text('Date Needed : ${data['neededDate'] ?? ''}',style:
                TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                ),),
                SizedBox(height: 14,),

                if(isDonated)
                  Row(
                  children: [
                    Icon(Icons.verified, color: Colors.green,),
                SizedBox(width: 8,),
                Text('Blood Donated Successfully',style: TextStyle(
                color: Colors.green,
                fontFamily: 'FugazOne',
                fontSize: 15,
                ),),
                ],
                  )
                else
                  SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(onPressed: (){
                  _confirmDonationDialog(doc.id, data['patientName'] ?? 'the patient',);
                },
                icon: Icon(Icons.volunteer_activism),
                label: Text('Marked as Donated',style: TextStyle(fontFamily: 'FugazOne',fontSize: 15),),
                style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                )
                ),
                ),
                )

                ],
                ),
                );
          });

        },
      )
      ),

    );
  }
}
