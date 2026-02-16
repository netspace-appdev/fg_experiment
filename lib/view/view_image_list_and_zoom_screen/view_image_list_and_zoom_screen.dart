import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shaerylproject/api_service/api_call.dart';
import 'package:shaerylproject/utils/app_images/app_images.dart';
import 'package:shaerylproject/utils/constants/constants.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:shaerylproject/utils/widgets/button.dart';
import 'package:shaerylproject/utils/widgets/custom_widgets.dart';
import '../../utils/theme_data/string_file.dart';

class ViewImageListAndZoomScreen extends StatefulWidget {
  final String image;
  final List<String> imageList;
  const ViewImageListAndZoomScreen({super.key, required this.image, required this.imageList});

  @override
  State<ViewImageListAndZoomScreen> createState() => _ViewImageListAndZoomScreenState();
}

class _ViewImageListAndZoomScreenState extends State<ViewImageListAndZoomScreen> {
  RxString selectedImage = ''.obs;

  @override
  void initState() {
    super.initState();
    selectedImage.value = '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: InteractiveViewer(
        panEnabled: true,
        boundaryMargin: const EdgeInsets.all(0),
        minScale: 0.5,
        maxScale: 5.0,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16.0.h),
                child: Column(
                  children: [
                    verSpace(30.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CustomAppButton(
                          text: StringFile.close,
                          color: backgroundColor,
                          horizontal: 30.w,
                          height: 35.h,
                          textColor: black131313,
                          buttonTapped: () {
                            Get.back();
                          },
                          checkVertical: true,
                          border: Border.all(color: colorBlack26),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(color: colorBlack54),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Container(
                  height: 400.h,
                  width: double.infinity,
                  color: whiteColor,
                  child: Center(
                    child: Image.network(
                      selectedImage.value == '' ? widget.image : selectedImage.value,
                      fit: BoxFit.contain,
                      errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                        return SizedBox(
                          height: 297.h,
                          width: 297.w,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    AppImages.brokenImage,
                                    height: 40.h,
                                    width: 40.w,
                                  ),
                                  horSpace(6.w),
                                  const Text(
                                    'Watch',
                                    style: TextStyle(fontSize: 20),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              verSpace(10.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: widget.imageList.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15.0,
                    mainAxisSpacing: 15.0,
                  ),
                  itemBuilder: (context, index) {
                    var imageUrl = widget.imageList[index];
                    imageUrl = imageUrl.startsWith('http') ? widget.imageList[index] : "$imageUri/${widget.imageList[index]}";

                    return InkWell(
                      onTap: () {
                        setState(() {
                          printMyLog(selectedImage.value);
                          selectedImage.value = imageUrl;
                        });
                      },
                      child: Container(
                        color: whiteColor,
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                color: colorBlue,
                                value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
                              ),
                            );
                          },
                          errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                            return SizedBox(
                              height: 297.h,
                              width: 297.w,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        AppImages.brokenImage,
                                        height: 40.h,
                                        width: 40.w,
                                      ),
                                      horSpace(6.w),
                                      const Text(
                                        'Watch',
                                        style: TextStyle(fontSize: 20),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              verSpace(30.h),
            ],
          ),
        ),
      ),
    );
  }
}
