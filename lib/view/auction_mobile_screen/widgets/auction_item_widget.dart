import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../utils/theme_data/color_util.dart';

class AuctionItemWidget extends StatelessWidget {
  final Map<String, dynamic> auction;
  
  const AuctionItemWidget({
    super.key,
    required this.auction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Section
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12.r),
              topRight: Radius.circular(12.r),
            ),
            child: Image.network(
              auction['imageUrl'] ?? 'https://via.placeholder.com/300x200',
              height: 150.h,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 150.h,
                  width: double.infinity,
                  color: lightGray,
                  child: Icon(
                    Icons.image_not_supported,
                    color: taupeGray,
                    size: 40.sp,
                  ),
                );
              },
            ),
          ),
          
          // Content Section
          Padding(
            padding: EdgeInsets.all(15.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Status
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        auction['title'] ?? 'Auction Item',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: black131313,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    _buildStatusChip(auction['status'] ?? 'Unknown'),
                  ],
                ),
                
                SizedBox(height: 8.h),
                
                // Description
                Text(
                  auction['description'] ?? 'No description available',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: taupeGray,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                
                SizedBox(height: 12.h),
                
                // Bid and Time Info
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Bid',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: taupeGray,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '\$${(auction['currentBid'] ?? 0.0).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Ends In',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: taupeGray,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            _formatTimeRemaining(auction['endTime']),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: _getTimeColor(auction['endTime']),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: 15.h),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _handleViewDetails(auction),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: Text(
                          'View Details',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _handlePlaceBid(auction),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: Text(
                          'Place Bid',
                          style: TextStyle(
                            color: whiteColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color chipColor;
    Color textColor;
    
    switch (status.toLowerCase()) {
      case 'live':
        chipColor = Colors.red;
        textColor = whiteColor;
        break;
      case 'upcoming':
        chipColor = Colors.orange;
        textColor = whiteColor;
        break;
      case 'past':
        chipColor = taupeGray;
        textColor = whiteColor;
        break;
      default:
        chipColor = lightGray;
        textColor = taupeGray;
    }
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: chipColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontSize: 10.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _formatTimeRemaining(dynamic endTime) {
    if (endTime == null) return 'Unknown';
    
    DateTime endDateTime;
    if (endTime is DateTime) {
      endDateTime = endTime;
    } else if (endTime is String) {
      endDateTime = DateTime.tryParse(endTime) ?? DateTime.now();
    } else {
      return 'Unknown';
    }
    
    final now = DateTime.now();
    final difference = endDateTime.difference(now);
    
    if (difference.isNegative) {
      return 'Ended';
    }
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ${difference.inHours % 24}h';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ${difference.inMinutes % 60}m';
    } else {
      return '${difference.inMinutes}m';
    }
  }

  Color _getTimeColor(dynamic endTime) {
    if (endTime == null) return taupeGray;
    
    DateTime endDateTime;
    if (endTime is DateTime) {
      endDateTime = endTime;
    } else if (endTime is String) {
      endDateTime = DateTime.tryParse(endTime) ?? DateTime.now();
    } else {
      return taupeGray;
    }
    
    final now = DateTime.now();
    final difference = endDateTime.difference(now);
    
    if (difference.isNegative) {
      return taupeGray;
    }
    
    if (difference.inHours < 1) {
      return Colors.red;
    } else if (difference.inHours < 24) {
      return Colors.orange;
    } else {
      return primaryColor;
    }
  }

  void _handleViewDetails(Map<String, dynamic> auction) {
    Get.snackbar(
      'View Details',
      'Opening details for ${auction['title']}',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _handlePlaceBid(Map<String, dynamic> auction) {
    Get.snackbar(
      'Place Bid',
      'Opening bid form for ${auction['title']}',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
} 