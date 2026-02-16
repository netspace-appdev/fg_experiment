import 'package:get_storage/get_storage.dart';

///deployement link
// const String baseUri = "https://asn-api-uat.shaeryldatatech.in";
//production
const String baseUri = "https://www.futuregrail.com/api";
// const String baseUri = "https://asn-api-qa.shaeryldatatech.in";
// const String baseUri = "https://asn-api-app.shaeryldatatech.in";q
// const String imageUri = "https://asnbucketdevqa.s3.amazonaws.com";
//production image uri
const String imageUri = "https://d3uwo5oqixn6qw.cloudfront.net";
// const String imageUri =     "https://d3uwo5oqixn6qw.cloudfront.net"; //local image uri

///live link
const String somethingWrong = "Something went wrong!";
const String responseMessage = "No response data found!";
const String interNetMessage = "Please check your internet connection and try again later.";
const String connectionTimeOutMessage = "Ops.. Server not working or might be in maintenance. Please Try Again Later";
const String authenticationMessage = "The session has been expired. Please log in again.";
const String tryAgain = "Try again";
int serviceCallCount = 0;
final storage = GetStorage();
