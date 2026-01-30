import 'package:flutter/material.dart';

class Pagination extends StatelessWidget {
  final int length;
  final double page;

  const Pagination({
    Key? key,
    required this.length,
    required this.page,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(length, (index) {
        bool active = (page.round() == index);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 10,
          width: active ? 22 : 10,
          decoration: BoxDecoration(
            color: active ? Colors.black : Colors.grey.shade400,
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }),
    );
  }
}

