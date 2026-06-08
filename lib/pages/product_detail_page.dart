import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProductDetailPage extends StatelessWidget {
  final String productId;
  final String name;
  final int price;
  final String description;
  final String role;

  const ProductDetailPage({
    super.key,
    required this.productId,
    required this.name,
    required this.price,
    required this.description,
    required this.role,
  });

  Future buyProduct(BuildContext context) async {
    final qtyController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(
            role == 'mitra'
                ? 'Refill Parfum'
                : 'Beli Parfum',
          ),
          content: TextField(
            controller: qtyController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Qty (ml)',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Batal',
              ),
            ),
            TextButton(
              onPressed: () async {
                try {
                  final qty =
                      int.tryParse(
                    qtyController.text,
                  );

                  if (qty == null ||
                      qty <= 0) {
                    ScaffoldMessenger.of(
                            context)
                        .showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Masukkan qty yang valid',
                        ),
                      ),
                    );
                    return;
                  }

                  final total =
                      qty * price;

                  final user =
                      FirebaseAuth
                          .instance
                          .currentUser!;

                  final uid =
                      user.uid;

                  final userDoc =
                      await FirebaseFirestore
                          .instance
                          .collection(
                              'users')
                          .doc(uid)
                          .get();

                  final userData =
                      userDoc.data() ??
                          {};

                  String customerName =
                      '';

                  if (userData
                          .containsKey(
                              'name') &&
                      userData['name']
                          .toString()
                          .trim()
                          .isNotEmpty) {
                    customerName =
                        userData['name'];
                  } else if (user
                          .displayName !=
                      null) {
                    customerName =
                        user.displayName!;
                  } else {
                    customerName =
                        user.email ??
                            'User';
                  }

                  String customerEmail =
                      '';

                  if (userData
                          .containsKey(
                              'email') &&
                      userData['email']
                          .toString()
                          .trim()
                          .isNotEmpty) {
                    customerEmail =
                        userData['email'];
                  } else {
                    customerEmail =
                        user.email ??
                            '';
                  }

                  print(
                    'CUSTOMER NAME = $customerName',
                  );

                  print(
                    'CUSTOMER EMAIL = $customerEmail',
                  );

                  // ==========================
                  // TRANSACTION
                  // ==========================

                  await FirebaseFirestore
                      .instance
                      .collection(
                          'transactions')
                      .add({
                    'productId':
                        productId,

                    'productName':
                        name,

                    'price':
                        price,

                    'qty':
                        qty,

                    'total':
                        total,

                    'role':
                        role,

                    'userId':
                        uid,

                    'customerName':
                        customerName,

                    'customerEmail':
                        customerEmail,

                    'status':
                        'pending',

                    'createdAt':
                        Timestamp.now(),
                  });

                  // ==========================
                  // NOTIF ADMIN
                  // ==========================

                  await FirebaseFirestore
                      .instance
                      .collection(
                          'notifications')
                      .add({
                    'title':
                        role ==
                                'mitra'
                            ? 'Refill Baru'
                            : 'Pembelian Baru',

                    'message':
                        role ==
                                'mitra'
                            ? '$customerName melakukan refill $name ($qty ml)'
                            : '$customerName membeli $name ($qty ml)',

                    'targetRole':
                        'admin',

                    'targetUserId':
                        '',

                    'isRead':
                        false,

                    'createdAt':
                        Timestamp.now(),
                  });

                  Navigator.pop(
                    context,
                  );

                  ScaffoldMessenger.of(
                          context)
                      .showSnackBar(
                    SnackBar(
                      content: Text(
                        role ==
                                'mitra'
                            ? 'Refill berhasil'
                            : 'Pembelian berhasil',
                      ),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(
                          context)
                      .showSnackBar(
                    SnackBar(
                      content:
                          Text(
                        e.toString(),
                      ),
                    ),
                  );
                }
              },
              child: const Text(
                'Simpan',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(
      BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Produk',
        ),
      ),
      body: Padding(
        padding:
            const EdgeInsets.all(
                20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .start,
          children: [
            Container(
              height: 220,
              width:
                  double.infinity,
              decoration:
                  BoxDecoration(
                color: Colors
                    .purple
                    .shade100,
                borderRadius:
                    BorderRadius
                        .circular(
                            20),
              ),
              child:
                  const Icon(
                Icons.local_mall,
                size: 100,
                color: Colors
                    .purple,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Text(
              name,
              style:
                  const TextStyle(
                fontSize: 28,
                fontWeight:
                    FontWeight
                        .bold,
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            Text(
              'Rp $price / ml',
              style: TextStyle(
                fontSize: 20,
                color: Colors
                    .green
                    .shade700,
                fontWeight:
                    FontWeight
                        .bold,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            const Text(
              'Deskripsi Aroma',
              style:
                  TextStyle(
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
              description
                      .isEmpty
                  ? 'Belum ada deskripsi'
                  : description,
              style:
                  const TextStyle(
                fontSize: 16,
              ),
            ),
            const Spacer(),
            SizedBox(
              width:
                  double.infinity,
              height: 50,
              child:
                  ElevatedButton(
                onPressed: () {
                  buyProduct(
                    context,
                  );
                },
                child: Text(
                  role ==
                          'mitra'
                      ? 'REFILL SEKARANG'
                      : 'BELI SEKARANG',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}