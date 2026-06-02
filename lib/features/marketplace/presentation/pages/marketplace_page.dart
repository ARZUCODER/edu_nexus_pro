import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/neon_button.dart';
import '../../../auth/data/models/user_model.dart';
import '../../data/models/market_item_model.dart';

class MarketplacePage extends StatelessWidget {
  final UserModel user;

  const MarketplacePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final items = MarketItemModel.dummyItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Marketplace"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.amber),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.monetization_on, color: Colors.amber, size: 16),
                    const SizedBox(width: 5),
                    Text("${user.coins}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final canBuy = user.coins >= item.price;

          return GlassContainer(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(child: Icon(Icons.shopping_bag, size: 50, color: Colors.white54)),
                  ),
                ),
                const SizedBox(height: 10),
                Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                Text("${item.price} Coins", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: NeonButton(
                    text: canBuy ? "BUY" : "NEED COINS",
                    color: canBuy ? AppColors.success : Colors.grey,
                    onPressed: canBuy
                        ? () {
                      // Buy logic here (Bloc event)
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Purchase request sent!")));
                    }
                        : () {},
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}