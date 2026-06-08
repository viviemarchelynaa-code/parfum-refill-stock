import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationPage extends StatelessWidget {
  final String role;

  const NotificationPage({
    super.key,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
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

    query = query.orderBy(
      'createdAt',
      descending: true,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifikasi',
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: query.snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
              ),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada notifikasi',
              ),
            );
          }

          final notifications =
              snapshot.data!.docs;

          return ListView.builder(
            itemCount:
                notifications.length,

            itemBuilder:
                (context, index) {
              final notif =
                  notifications[index];

              final data =
                  notif.data()
                      as Map<String,
                          dynamic>;

              return Card(
                margin:
                    const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),

                child: ListTile(
                  leading: Icon(
                    data['isRead'] ==
                            true
                        ? Icons
                            .notifications_none
                        : Icons
                            .notifications_active,
                    color:
                        Colors.orange,
                  ),

                  title: Text(
                    data['title'] ??
                        '',
                  ),

                  subtitle: Text(
                    data['message'] ??
                        '',
                  ),

                  trailing: data[
                              'isRead'] ==
                          true
                      ? null
                      : IconButton(
                          icon:
                              const Icon(
                            Icons.done,
                          ),

                          onPressed:
                              () async {
                            await FirebaseFirestore
                                .instance
                                .collection(
                                    'notifications')
                                .doc(
                                  notif.id,
                                )
                                .update({
                              'isRead':
                                  true,
                            });
                          },
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}