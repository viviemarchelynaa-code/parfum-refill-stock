import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddProductPage extends StatefulWidget {

  final String? docId;
  final String? oldName;
  final int? oldPrice;
  final String? oldDescription;

  const AddProductPage({
    super.key,
    this.docId,
    this.oldName,
    this.oldPrice,
    this.oldDescription,
  });

  @override
  State<AddProductPage> createState() =>
      _AddProductPageState();
}

class _AddProductPageState
    extends State<AddProductPage> {

  final nameController =
      TextEditingController();

  final priceController =
      TextEditingController();

  final descriptionController =
      TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.oldName != null) {

      nameController.text =
          widget.oldName!;

      priceController.text =
          widget.oldPrice.toString();

      descriptionController.text =
          widget.oldDescription ?? '';
    }
  }

  // =========================
  // SAVE PRODUCT
  // =========================

  Future saveProduct() async {

    if (nameController.text
            .trim()
            .isEmpty ||
        priceController.text
            .trim()
            .isEmpty) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(
          content: Text(
            'Semua field wajib diisi',
          ),
        ),
      );

      return;
    }

    final price = int.tryParse(
      priceController.text,
    );

    if (price == null) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(
          content: Text(
            'Harga harus angka',
          ),
        ),
      );

      return;
    }

    try {

      setState(() {
        isLoading = true;
      });

      // ADD
      if (widget.docId == null) {

        await FirebaseFirestore.instance
            .collection('products')
            .add({

          'name':
              nameController.text.trim(),

          'price': price,

          'description':
              descriptionController.text
                  .trim(),

          'createdAt':
              Timestamp.now(),
        });

      }

      // UPDATE
      else {

        await FirebaseFirestore.instance
            .collection('products')
            .doc(widget.docId)
            .update({

          'name':
              nameController.text.trim(),

          'price': price,

          'description':
              descriptionController.text
                  .trim(),
        });
      }

      Navigator.pop(context);

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );

    } finally {

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {

    nameController.dispose();

    priceController.dispose();

    descriptionController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: Text(
          widget.docId == null
              ? 'Tambah Parfum'
              : 'Edit Parfum',
        ),
      ),

      body: Padding(

        padding:
            const EdgeInsets.all(20),

        child: SingleChildScrollView(

          child: Column(

            children: [

              // NAMA
              TextField(

                controller:
                    nameController,

                decoration:
                    const InputDecoration(

                  labelText:
                      'Nama Parfum',

                  border:
                      OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              // HARGA
              TextField(

                controller:
                    priceController,

                keyboardType:
                    TextInputType.number,

                decoration:
                    const InputDecoration(

                  labelText:
                      'Harga per ml',

                  border:
                      OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              // DESKRIPSI
              TextField(

                controller:
                    descriptionController,

                maxLines: 5,

                decoration:
                    const InputDecoration(

                  labelText:
                      'Deskripsi Aroma',

                  border:
                      OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(

                width: double.infinity,

                height: 50,

                child: ElevatedButton(

                  onPressed:
                      isLoading
                          ? null
                          : saveProduct,

                  child:
                      isLoading

                          ? const CircularProgressIndicator(
                              color:
                                  Colors.white,
                            )

                          : Text(
                              widget.docId ==
                                      null
                                  ? 'Simpan'
                                  : 'Update',
                            ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}