class CombinedProduct {
  final String id;
  final String name;
  final String? thumbnailUrl;
  final String? refNo;
  final String source; //
  final String? assetId;
  final String? endTime;
  final String? auctionId;
  final String? currentLotNumber;
  final String? status;
  final dynamic rawData;

  CombinedProduct({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.refNo,
    required this.source,//
    required this.assetId,
    required this.endTime,
    required this.auctionId,
    required this.currentLotNumber,
    required this.status,
    this.rawData,
  });
}
