import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/notification_listener.dart';
import '../services/auth_service.dart';
import 'add_product_page.dart';
import 'notification_page.dart';
import 'product_detail_page.dart';
import 'transaction_page.dart';

class HomePage extends StatefulWidget {
const HomePage({super.key});

@override
State<HomePage> createState() =>
_HomePageState();
}

class _HomePageState
extends State<HomePage> {

final AuthService authService =
AuthService();

String role = 'customer';

bool isLoading = true;

Future getUserRole() async {

try {

  final uid =
      FirebaseAuth.instance
          .currentUser!
          .uid;

  final userData =
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

  final userRole =
      userData.data()?['role']
          ?? 'customer';

  if (!mounted) return;

  setState(() {

    role = userRole;

    isLoading = false;
  });

  AppNotificationListener.start(
  userRole,
);

} catch (e) {

  if (!mounted) return;

  setState(() {

    role = 'customer';

    isLoading = false;
  });
}


}

Future deleteProduct(
String docId,
) async {

await FirebaseFirestore.instance
    .collection('products')
    .doc(docId)
    .delete();

}

Future createNotification({

required String title,

required String message,

}) async {

await FirebaseFirestore.instance
    .collection('notifications')
    .add({

  'title': title,

  'message': message,

  'targetRole': 'admin',

  'isRead': false,

  'createdAt':
      Timestamp.now(),
});

}

Future buyProduct({

required String productId,

required String productName,

required int price,

}) async {

final qtyController =
    TextEditingController();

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

        keyboardType:
            TextInputType.number,

        decoration:
            const InputDecoration(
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

            final qty =
                int.tryParse(
              qtyController.text,
            );

            if (qty == null) {

              ScaffoldMessenger.of(
                      context)
                  .showSnackBar(

                const SnackBar(
                  content: Text(
                    'Qty harus angka',
                  ),
                ),
              );

              return;
            }

            final total =
                qty * price;

            final uid =
                FirebaseAuth.instance
                    .currentUser!
                    .uid;

            await FirebaseFirestore
                .instance
                .collection(
                    'transactions')
                .add({

              'productId':
                  productId,

              'productName':
                  productName,

              'price': price,

              'qty': qty,

              'total': total,

              'role': role,

              'userId': uid,

              'status': 'pending',

              'createdAt':
                  Timestamp.now(),
            });

            await createNotification(

              title:
                  role == 'mitra'
                      ? 'Refill Baru'
                      : 'Pembelian Baru',

              message:
                  '$productName ($qty ml)',
            );

            Navigator.pop(context);

            ScaffoldMessenger.of(
                    context)
                .showSnackBar(

              SnackBar(

                content: Text(

                  role == 'mitra'
                      ? 'Refill berhasil'
                      : 'Pembelian berhasil',
                ),
              ),
            );
          },

          child: const Text(
            'Simpan',
          ),
        )
      ],
    );
  },
);

}

@override
void initState() {
  super.initState();

  getUserRole();
}


@override
Widget build(BuildContext context) {

if (isLoading) {

  return const Scaffold(

    body: Center(
      child:
          CircularProgressIndicator(),
    ),
  );
}
final uid =
    FirebaseAuth.instance
        .currentUser!
        .uid;

return Scaffold(

  appBar: AppBar(

    title: Text(
      'RefillScent ($role)',
    ),

    actions: [

      StreamBuilder<QuerySnapshot>(

        stream: role == 'admin'

    ? FirebaseFirestore.instance
        .collection(
            'notifications')
        .where(
          'targetRole',
          isEqualTo: 'admin',
        )
        .where(
          'isRead',
          isEqualTo: false,
        )
        .snapshots()

    : FirebaseFirestore.instance
        .collection(
            'notifications')
        .where(
          'targetUserId',
          isEqualTo: uid,
        )
        .where(
          'isRead',
          isEqualTo: false,
        )
        .snapshots(),

        builder:
            (context, snapshot) {

          final count =
              snapshot.data
                  ?.docs
                  .length ??
              0;

          return Stack(

            children: [

              IconButton(

                icon: const Icon(
                  Icons
                      .notifications,
                ),

                onPressed: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder: (_) =>
                          NotificationPage(
                        role:
                            role,
                      ),
                    ),
                  );
                },
              ),

              if (count > 0)

                Positioned(

                  right: 8,

                  top: 8,

                  child: Container(

                    padding:
                        const EdgeInsets
                            .all(4),

                    decoration:
                        const BoxDecoration(

                      color:
                          Colors.red,

                      shape:
                          BoxShape.circle,
                    ),

                    child: Text(

                      count
                          .toString(),

                      style:
                          const TextStyle(

                        color:
                            Colors.white,

                        fontSize:
                            10,
                      ),
                    ),
                  ),
                )
            ],
          );
        },
      ),

      IconButton(

        onPressed: () {

          Navigator.push(

            context,

            MaterialPageRoute(

              builder: (_) =>
                  TransactionPage(
                role: role,
              ),
            ),
          );
        },

        icon: const Icon(
          Icons.receipt_long,
        ),
      ),

      IconButton(

        onPressed: () async {

          await authService
              .logout();
        },

        icon: const Icon(
          Icons.logout,
        ),
      )
    ],
  ),

  floatingActionButton:
      role == 'admin'

          ? FloatingActionButton(

              child: const Icon(
                Icons.add,
              ),

              onPressed: () {

                Navigator.push(

                  context,

                  MaterialPageRoute(

                    builder:
                        (context) =>
                            const AddProductPage(),
                  ),
                );
              },
            )

          : null,

  body: StreamBuilder<QuerySnapshot>(

    stream:
        FirebaseFirestore.instance
            .collection('products')
            .orderBy(
              'createdAt',
              descending: true,
            )
            .snapshots(),

    builder: (context, snapshot) {

      if (!snapshot.hasData) {

        return const Center(
          child:
              CircularProgressIndicator(),
        );
      }

      final data =
          snapshot.data!.docs;

      if (data.isEmpty) {

        return const Center(
          child:
              Text('Belum ada parfum'),
        );
      }

      return ListView.builder(

        itemCount: data.length,

        itemBuilder:
            (context, index) {

          final product =
              data[index];

          return Card(

            margin:
                const EdgeInsets
                    .symmetric(
              horizontal: 10,
              vertical: 5,
            ),

            child: ListTile(

              onTap: () {

                Navigator.push(

                  context,

                  MaterialPageRoute(

                    builder: (_) =>
                        ProductDetailPage(

                      productId:
                          product.id,

                      name:
                          product['name'],

                      price:
                          product['price'],

                      description:
                          product['description'] ??
                              '',

                      role: role,
                    ),
                  ),
                );
              },

              title: Text(
                product['name'],
              ),

              subtitle: Text(
                'Rp ${product['price']} / ml',
              ),

              trailing:

                  role == 'admin'

                      ? Row(

                          mainAxisSize:
                              MainAxisSize.min,

                          children: [

                            IconButton(

                              icon:
                                  const Icon(
                                Icons.edit,
                              ),

                              onPressed:
                                  () {

                                Navigator.push(

                                  context,

                                  MaterialPageRoute(

                                    builder: (_) =>
                                        AddProductPage(

                                      docId:
                                          product.id,

                                      oldName:
                                          product['name'],

                                      oldPrice:
                                          product['price'],

                                      oldDescription:
                                          product['description'],
                                    ),
                                  ),
                                );
                              },
                            ),

                            IconButton(

                              icon:
                                  const Icon(
                                Icons.delete,
                                color:
                                    Colors.red,
                              ),

                              onPressed:
                                  () {

                                deleteProduct(
                                  product.id,
                                );
                              },
                            )
                          ],
                        )

                      : ElevatedButton(

                          onPressed:
                              () {

                            buyProduct(

                              productId:
                                  product.id,

                              productName:
                                  product['name'],

                              price:
                                  product['price'],
                            );
                          },

                          child: Text(

                            role == 'mitra'
                                ? 'REFILL'
                                : 'BELI',
                          ),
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
