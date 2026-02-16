import 'package:flutter/material.dart';

class AuctionHeaderWidget extends StatelessWidget {
  const AuctionHeaderWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text('Welcome to Auctions', style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}