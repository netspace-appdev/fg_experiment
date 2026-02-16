import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get.dart' as getX;
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';
import '../../utils/widgets/custom_widgets.dart';
import 'package:shaerylproject/controller/faq_controller/faq_controller.dart';

class AuctionAndBiddingDetailClass extends StatefulWidget {
  const AuctionAndBiddingDetailClass({super.key});

  @override
  State<AuctionAndBiddingDetailClass> createState() => _AuctionAndBiddingDetailClassState();
}

class _AuctionAndBiddingDetailClassState extends State<AuctionAndBiddingDetailClass> {
  final FaqController faqController = Get.put(FaqController());
  @override
  void initState() {
    super.initState();

    faqController.selectAuctionAndBidding = List.generate(
      faqController.auctionAndBiddingList.length,
      (index) => false.obs,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        faqController.auctionAndBiddingList.length,
        (index) => InkWell(
          splashColor: Colors.transparent,
          onTap: () {
            setState(() {
              bool isSelected = faqController.selectAuctionAndBidding![index].value;
              // Set all items to false
              for (var i = 0; i < faqController.selectAuctionAndBidding!.length; i++) {
                faqController.selectAuctionAndBidding![i].value = false;
              }
              // Toggle the selected state of the clicked item
              faqController.selectAuctionAndBidding![index].value = !isSelected;
            });
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 24,
                    child: getCustomText(
                      "${faqController.auctionAndBiddingList[index]["title"]}",
                      17.sp,
                      black131313,
                      weight: FontWeight.w400,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    faqController.selectAuctionAndBidding![index].value ? Icons.remove : Icons.add,
                    color: darkGray,
                  ),
                ],
              ),
              verSpace(3.h),
              commonContainer(),
              faqController.selectAuctionAndBidding![index].value
                  ? Padding(
                      padding: EdgeInsets.only(top: 20.0.h),
                      child: Column(
                        children: [
                          getCustomText(
                            StringFile.biddingTypically,
                            15.sp,
                            darkBlack,
                            weight: FontWeight.w400,
                          ),
                          verSpace(10.h),
                          const AuctionTable(),
                        ],
                      ),
                    )
                  : const SizedBox(),
              verSpace(25.h),
            ],
          ),
        ),
      ),
    );
  }
}

class AuctionTable extends StatelessWidget {
  const AuctionTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Table(
      border: TableBorder.all(color: Colors.black),
      columnWidths: const {
        0: FlexColumnWidth(1),
        1: FlexColumnWidth(1),
      },
      children: [
        _buildTableRow('Amount', 'Increment', isHeader: true),
        _buildTableRow('US\$1000 - US\$2000', 'by US\$100s'),
        _buildTableRow('US\$2000 – US\$5000', 'by US\$200s'),
        _buildTableRow('US\$5,000 – US\$10,000', 'by US\$500s'),
        _buildTableRow('US\$10,000 – US\$20,000', 'by US\$1,000s'),
        _buildTableRow('US\$20,000 – US\$100,000', 'by US\$2,000s'),
        _buildTableRow('US\$100,000 – US\$300,000', 'by US\$5,000s'),
        _buildTableRow('US\$300,000 – US\$1M', 'by US\$10,000s'),
        _buildTableRow('Above US\$1M', 'At Auctioneer\'s discretion'),
      ],
    );
  }

  TableRow _buildTableRow(String amount, String increment, {bool isHeader = false}) {
    return TableRow(
      children: [
        Container(
          height: isHeader ? 50.h : 60.h,
          padding: EdgeInsets.symmetric(horizontal: 15.0.w),
          child: isHeader
              ? Center(
                  child: getCustomText(
                    amount,
                    16.sp,
                    black131313,
                    weight: FontWeight.bold,
                  ),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: getCustomText(
                        amount,
                        15.sp,
                        black131313,
                      ),
                    ),
                  ],
                ),
        ),
        Container(
          height: isHeader ? 50.h : 60.h,
          padding: EdgeInsets.symmetric(horizontal: 15.0.w),
          child: isHeader
              ? Center(
                  child: getCustomText(
                    increment,
                    16.sp,
                    black131313,
                    weight: FontWeight.bold,
                  ),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: getCustomText(
                        increment,
                        15.sp,
                        black131313,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
