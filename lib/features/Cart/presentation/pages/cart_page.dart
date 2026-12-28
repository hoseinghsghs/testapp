import 'package:flutter/material.dart';

class CartPage extends StatelessWidget {
  final String cartid;

  const CartPage({super.key, required this.cartid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("سبد خرید `$cartid`")),
      body: Column(
        children: [
          Text("سبد خرید شما خالی است"),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text("back"),
          ),
        ],
      ),
    );
  }
}
