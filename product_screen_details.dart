                                    
Product Original Screen - Code Analysis & Understanding
🏗️ Overall Architecture
This is a Flutter mobile auction application built using:
GetX for state management
WebSocket for real-time auction updates
Provider for dependency injection
Cached Network Image for image handling

 Main Screen Purpose
The ProductPageMobileRegister screen displays detailed auction lot information including:
Product images and details
Current bid information
Auction countdown timer
Bidding functionality
User registration status
============================================================
Key Components & Structure
============================================================
1. State Management (ProductController)
class ProductController extends GetxController {
  // Observable variables for UI state
  RxString statusValue = ''.obs;           // User registration status
  RxBool isStep2Active = false.obs;        // Bid selection step
  RxBool myBidsValue = false.obs;         // Show/hide user bids
  RxString selectedText = ''.obs;          // Selected bid amount
  RxBool isTaxesInfoVisible = false.obs;  // Tax info tooltip
  RxBool isPriceInfoVisible = false.obs;  // Price info tooltip
}

Real-time WebSocket Integration (AuctionSocketService)
Live auction updates via WebSocket connection
Real-time bid history updates
Dynamic auction phase management
Automatic reconnection on connection loss

Data Models
GetLotNumbersDetailModel: Main auction data structure
Auction: Individual auction information
AssetEdition: Product/asset details
CurrentBidData: Current bidding information

Core Functionality
A. Product Display
Main product image with zoom capability
Thumbnail gallery with horizontal scrolling
Product details: Name, reference number, year, lot number
Price range: Min-Max estimate prices
Tax information with expandable tooltips

Auction Status & Timing
Countdown timer (Days, Hours, Minutes, Seconds)
Auction status (Active, Ended, Expired)
Reserve price status (Met/Not Met)
Dynamic phase indicators

Bidding System
Bid amount selection with predefined increments
Current bid display
User's maximum bid vs other bidders
Bid history table with color coding
Real-time bid updates via WebSocket

User Management
Registration status (Pending, Accepted, Rejected)
Login/Register button based on user state
Favorite functionality for products
=========================================================
 Navigation & Flow
 ========================================================
 Lot Navigation
 // Previous/Next lot navigation
var result = getPrevAndNext(arr ?? [], currentUserLotNumber ?? '');
String? newLotNumber = result['previous']; // or 'next'

Screen Transitions
Back navigation with route preservation
Lot switching with data refresh
Registration form navigation
Auction catalogue return
=========================================================
Performance Features
Image Caching
Widget _buildStableCachedImage(String imageUrl) {
  return CachedNetworkImage(
    key: ValueKey(imageUrl), 
    imageUrl: imageUrl,
    fit: BoxFit.cover,
    fadeInDuration: const Duration(milliseconds: 300),
    placeholder: (context, url) => _buildPlaceholder(),
    errorWidget: (context, url, error) => const Icon(Icons.error),
  );
}

=========================================================
Background Processing
Future<List<WatchDetail>> parseWatchDetailsInBackground(String input) async {
  return compute(parseWatchDetails, input); // Isolate thread processing
}
============================================================
Security & Authentication
Token-based authentication for API calls
WebSocket token validation
User session management
Route protection based on authentication status
============================================================
Data Flow
Initial Load: Fetch auction registration and lot details
WebSocket Connection: Establish real-time updates
User Interaction: Handle bids, favorites, navigation
State Updates: Refresh UI based on real-time data
Navigation: Preserve state during screen transitions
�� UI/UX Features


============================================================
UI/UX Features
Responsive design with ScreenUtil
Custom animations and transitions
Interactive tooltips and expandable sections
Color-coded bid history (Green for winning, Red for losing)
Loading states and error handling
Pull-to-refresh functionality
=====================================================================
Key Technical Highlights
Real-time Updates: WebSocket integration for live auction data
State Persistence: Route data preservation across navigation
Image Management: Efficient caching and loading strategies
Performance Optimization: Background processing and lazy loading
Error Handling: Comprehensive error states and recovery
Navigation Management: Complex routing with state preservation

============================================================
This screen serves as the central hub for auction participation,
combining product discovery, bidding functionality, and real-time 
updates in a single, comprehensive interface.







