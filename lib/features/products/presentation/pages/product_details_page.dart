import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProductDetailsPage extends StatefulWidget {
  final int productid;
  const ProductDetailsPage({super.key, required this.productid});

  @override
  State<ProductDetailsPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductDetailsPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فروشگاه من')),
      body: Column(
        children: [
          ElevatedButton(onPressed: () => context.pop(), child: Text("back")),
          Text("${widget.productid}"),
        ],
      ),
    );
  }
}
