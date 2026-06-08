import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'local_notification_service.dart';

class AppNotificationListener {

  static void start(String role) {

    final uid =
        FirebaseAuth.instance
            .currentUser!
            .uid;

    Query query;

    if (role == 'admin') {

      query = FirebaseFirestore.instance
          .collection('notifications')
          .where(
            'targetRole',
            isEqualTo: 'admin',
          );

    } else {

      query = FirebaseFirestore.instance
          .collection('notifications')
          .where(
            'targetUserId',
            isEqualTo: uid,
          );
    }

    query.snapshots().listen(

      (snapshot) {

        for (var change
            in snapshot.docChanges) {

          if (change.type ==
              DocumentChangeType.added) {

            final data =
                change.doc.data()
                    as Map<String,
                        dynamic>;

            LocalNotificationService
                .showNotification(

              title:
                  data['title'] ?? '',

              body:
                  data['message'] ?? '',
            );
          }
        }
      },
    );
  }
}