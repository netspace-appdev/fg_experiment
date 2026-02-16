import 'package:flutter/material.dart';

class BrandViewCollectionScreen extends StatelessWidget {
  final String? brandName;

  const BrandViewCollectionScreen({Key? key, this.brandName})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(brandName ?? 'Brand')),
      body: Center(child: Text("Collection of $brandName")),
    );
  }
}