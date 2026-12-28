import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// class ProductPage extends StatefulWidget {
//   const ProductPage({super.key});

//   @override
//   State<ProductPage> createState() => _ProductPageState();
// }

// class _ProductPageState extends State<ProductPage> {
//   @override
//   void initState() {
//     super.initState();

//     context.read<ProductCubit>().fetchProducts();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('فروشگاه من')),
//       body: BlocBuilder<ProductCubit, ProductState>(
//         builder: (context, state) {
//           if (state.status == ProductStatus.loading) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (state.status == ProductStatus.error) {
//             return Center(
//               child: Text(state.errorMessage ?? 'خطایی رخ داده است'),
//             );
//           }

//           if (state.status == ProductStatus.success) {
//             return ListView.builder(
//               itemCount: state.products.length,
//               itemBuilder: (context, index) {
//                 final product = state.products[index];

//                 return ListTile(
//                   leading: const Icon(Icons.shopping_bag),
//                   title: Text(product.name),
//                   subtitle: Text('شناسه: ${product.id}'),
//                   trailing: Column(
//                     children: [
//                       Text('${product.price} تومان'),
//                       ElevatedButton(
//                         onPressed: () {
//                           Navigator.pushNamed(
//                             context,
//                             '/details',
//                             arguments: product.id,
//                           );
//                         },
//                         child: Text("صفحه جزئیات"),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             );
//           }

//           return const Center(child: Text('هنوز محصولی دریافت نشده است'));
//         },
//       ),
//     );
//   }
// }
class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  String? selectedCategory;
  bool acceptRules = false;
  String payment = 'online';
  bool notifications = false;
  final nameController = TextEditingController();
  String userName = '';
  static const String test_cart_id = "123456789";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فروشگاه')),
      body: ListView(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,

            spacing: 20,
            children: [
              ElevatedButton(
                onPressed: () {
                  context.push("/details/15");
                },
                child: const Text('جزئیات محصول'),
              ),
              ElevatedButton(
                onPressed: () {
                  context.push("/cart?cid=$test_cart_id");
                },
                child: const Text('سبد خرید'),
              ),
              ElevatedButton(
                onPressed: () {
                  context.push("/login");
                },
                child: const Text('لاگین'),
              ),
              TextField(
                decoration: InputDecoration(
                  labelText: 'نام محصول',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.blue, width: 2),
                  ),
                ),
              ),
              TextField(
                minLines: 3,
                maxLines: 5,
                maxLength: 300,
                autocorrect: false,
                keyboardType: TextInputType.text,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,

                decoration: InputDecoration(
                  labelText: "جست و جوی محصول",
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              DropdownButton<String>(
                value: selectedCategory,
                hint: const Text('انتخاب دسته‌بندی'),
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'mobile', child: Text('موبایل')),
                  DropdownMenuItem(value: 'laptop', child: Text('لپ‌تاپ')),
                  DropdownMenuItem(
                    value: 'accessories',
                    child: Text('لوازم جانبی'),
                  ),
                ],
                onChanged: (value) {
                  selectedCategory = value;
                },
              ),

              CheckboxListTile(
                title: const Text('پذیرش قوانین و مقررات'),

                subtitle: const Text('شرایط استفاده از فروشگاه را مطالعه کردم'),

                value: acceptRules,

                onChanged: (value) {
                  setState(() {
                    acceptRules = value!;
                  });
                },

                activeColor: Colors.green,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('پرداخت آنلاین'),
                    subtitle: const Text('پرداخت از طریق درگاه بانکی'),

                    value: 'online',
                    groupValue: payment,

                    onChanged: (value) {
                      setState(() {
                        payment = value!;
                      });
                    },

                    activeColor: Colors.green,
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  RadioListTile<String>(
                    title: const Text('پرداخت آنلاین'),
                    subtitle: const Text('پرداخت از طریق درگاه بانکی'),

                    value: 'offline',
                    groupValue: payment,

                    onChanged: (value) {
                      setState(() {
                        payment = value!;
                      });
                    },

                    activeColor: Colors.green,
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ],
              ),

              SwitchListTile(
                title: const Text('دریافت اعلان‌ها'),
                subtitle: const Text('اعلان تخفیف‌ها را دریافت کن'),

                value: notifications,

                onChanged: (value) {
                  setState(() {
                    notifications = value;
                  });
                },

                activeThumbColor: Colors.green,
              ),
              ElevatedButton(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                    initialDate: DateTime.now(),
                  );

                  if (date != null) {
                    print(date);
                  }
                },
                child: const Text('انتخاب تاریخ'),
              ),
              TextFormField(
                initialValue: "حسین",
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'نام کاربری استباه است';
                  }
                  if (value.length < 9) {
                    return 'رمز عبور حد اقل باید 8 رقم باشد';
                  }
                  return null;
                },
              ),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'نام شما'),
              ),

              ElevatedButton(
                onPressed: () {
                  final name = nameController.text;
                  setState(() {
                    userName = name;
                  });
                },
                child: const Text('نمایش نام'),
              ),
              Text('نام شما: $userName'),
            ],
          ),
        ],
      ),
    );
  }
}
