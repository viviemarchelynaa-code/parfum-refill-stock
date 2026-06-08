import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TransactionPage extends StatelessWidget {
  final String role;

  const TransactionPage({
    super.key,
    required this.role,
  });

  Future approveTransaction(
    DocumentSnapshot transaction,
  ) async {
    final data =
        transaction.data()
            as Map<String, dynamic>;

    await FirebaseFirestore.instance
        .collection('transactions')
        .doc(transaction.id)
        .update({
      'status': 'approved',
    });

    await FirebaseFirestore.instance
        .collection('notifications')
        .add({
      'targetUserId': data['userId'],

      'title': 'Transaksi Disetujui',

      'message':
          'Halo ${data['customerName'] ?? 'User'}, pesanan ${data['productName']} telah disetujui',

      'isRead': false,

      'createdAt': Timestamp.now(),
    });
  }

  Future rejectTransaction(
    DocumentSnapshot transaction,
  ) async {
    final data =
        transaction.data()
            as Map<String, dynamic>;

    await FirebaseFirestore.instance
        .collection('transactions')
        .doc(transaction.id)
        .update({
      'status': 'rejected',
    });

    await FirebaseFirestore.instance
        .collection('notifications')
        .add({
      'targetUserId': data['userId'],

      'title': 'Transaksi Ditolak',

      'message':
          'Halo ${data['customerName'] ?? 'User'}, pesanan ${data['productName']} ditolak',

      'isRead': false,

      'createdAt': Timestamp.now(),
    });
  }

  Color statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;

      case 'rejected':
        return Colors.red;

      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid =
        FirebaseAuth.instance
            .currentUser!
            .uid;

    Query query =
        FirebaseFirestore.instance
            .collection('transactions')
            .orderBy(
              'createdAt',
              descending: true,
            );

    if (role != 'admin') {
      query = query.where(
        'userId',
        isEqualTo: uid,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Transaksi',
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
                'Belum ada transaksi',
              ),
            );
          }

          final transactions =
              snapshot.data!.docs;

          return ListView.builder(
            itemCount:
                transactions.length,
            itemBuilder:
                (context, index) {
              final transaction =
                  transactions[index];

              final data =
                  transaction.data()
                      as Map<String,
                          dynamic>;

              final status =
                  data.containsKey(
                          'status')
                      ? data['status']
                      : 'pending';

              return Card(
                margin:
                    const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.all(
                    12,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Text(
                        data['productName'] ??
                            '-',
                        style:
                            const TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      Text(
                        'Harga/ml : Rp ${data['price'] ?? 0}',
                      ),

                      Text(
                        'Qty : ${data['qty'] ?? 0} ml',
                      ),

                      Text(
                        'Total : Rp ${data['total'] ?? 0}',
                      ),

                      if (role ==
                          'admin') ...[
                        Text(
                          'Nama : ${data['customerName'] ?? '-'}',
                        ),

                        Text(
                          'Email : ${data['customerEmail'] ?? '-'}',
                        ),
                      ],

                      Text(
                        'Role : ${data['role'] ?? '-'}',
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration:
                            BoxDecoration(
                          color:
                              statusColor(
                            status,
                          ),
                          borderRadius:
                              BorderRadius.circular(
                            10,
                          ),
                        ),
                        child: Text(
                          status
                              .toUpperCase(),
                          style:
                              const TextStyle(
                            color:
                                Colors
                                    .white,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      if (role ==
                              'admin' &&
                          status ==
                              'pending')
                        Row(
                          children: [
                            Expanded(
                              child:
                                  ElevatedButton(
                                style:
                                    ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Colors
                                          .green,
                                ),
                                onPressed:
                                    () async {
                                  await approveTransaction(
                                    transaction,
                                  );
                                },
                                child:
                                    const Text(
                                  'Approve',
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 10,
                            ),

                            Expanded(
                              child:
                                  ElevatedButton(
                                style:
                                    ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Colors
                                          .red,
                                ),
                                onPressed:
                                    () async {
                                  await rejectTransaction(
                                    transaction,
                                  );
                                },
                                child:
                                    const Text(
                                  'Reject',
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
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
