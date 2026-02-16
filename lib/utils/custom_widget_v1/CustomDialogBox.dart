import 'package:flutter/material.dart';

class CustomDialogBox extends StatelessWidget {
  final String title;
  final Widget child;
  final bool dismissible;
  final VoidCallback? onClose;

  const CustomDialogBox({
    Key? key,
    required this.title,
    required this.child,
    this.dismissible = false,
    this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      alignment: Alignment.center,
      insetPadding: const EdgeInsets.symmetric(horizontal: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Title + Close button
              Row(
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: onClose ?? () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// Body content
              child,
            ],
          ),
        ),
      ),
    );
  }
}
