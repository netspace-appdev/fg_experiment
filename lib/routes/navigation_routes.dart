import 'package:get/get.dart';
import 'package:shaerylproject/controller/buy_controller/BuyBindingV1.dart';
import 'package:shaerylproject/view/about_us_screen/about_us_screen.dart';
import 'package:shaerylproject/view/auction_mobile_screen/auction_mobile_screen.dart';
import 'package:shaerylproject/view/auction_mobile_screen/auction_mobile_screen_v1.dart';
import 'package:shaerylproject/view/event_screen/event_screen.dart';
import 'package:shaerylproject/view/event_screen/event_screen_v1.dart';
import 'package:shaerylproject/view/event_screen/host_an_event_screen.dart';
import 'package:shaerylproject/view/event_screen/read_more_screen.dart';
import 'package:shaerylproject/view/faq_screen/faq_screen.dart';
import 'package:shaerylproject/view/home_mobile_screen/home_page.dart';
import 'package:shaerylproject/view/media_mobile_screen/media_mobile_screen.dart';

import 'package:shaerylproject/view/my_dashboard_mobile_screen/auction_highlight_list_screen.dart';
import 'package:shaerylproject/view/my_dashboard_mobile_screen/my_dashboard_mobile_screen.dart';
import 'package:shaerylproject/view/my_profile_mobile_screen/my_profile_moblie_screen.dart';
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_mobile_register_screen.dart';
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_mobile_register_screen_v1.dart';
import 'package:shaerylproject/view/product_page_mobile_register_screen/product_page_register_form_screen.dart';
import 'package:shaerylproject/view/sell_screen/sell_screen.dart';

import 'package:shaerylproject/view/splash_screen/splash_screen.dart';
import '../controller/events_controller/EventBindingV1.dart';
import '../controller/museum_controller/MuseumBindingV1.dart';
import '../controller/service_controller/ServiceBindingV1.dart';
import '../view/buy_screen/buy_filter_screen_v1.dart';

import '../view/buy_screen/buy_now_details_screen_v1.dart';

import '../view/buy_screen/buy_screen_v1.dart';
import '../view/buy_screen/zoom_image_screen_buy_v1.dart';

import '../view/contact_screen/contact_screen_v1.dart';
import '../view/favorite_screen/favorite_screen.dart';
import '../view/forget_password_screen/forget_password_screen.dart';
import '../view/home_mobile_screen/home_screen_v1.dart';
import '../view/login_screen/login_screen.dart';

import '../view/login_screen/login_screen_v1.dart';
import '../view/product_page_mobile_register_screen/product_page_register_form_screen_v1.dart';


import '../view/museum_mobile_screen/museum_screen_v1.dart';

import '../view/privacy_policy_screen/privacy_policy_screen.dart';
import '../view/sell_screen/sell_your_watch_screen.dart';
import '../view/services_screen/services_screen_v1.dart';
import '../view/sign_up_screen/sign_up_step_screen.dart';
import '../view/terms_and_conditions_screen/terms_and_conditions_screen.dart';

class Pages {
  static String initRoute = routeSplash;
  static String routeSplash = "/splash";
  static String routeSignUpStep1 = "/SignUpStep1";
  static String routeLoginPage = "/loginPage";
  static String routeLoginPageV1 = "/loginPageV1";
  static String routeProductPageRegisterFormV1 = "/productPageRegisterFormV1";
  static String routeHome = "/home";
  static String routeAuction = "/auction";
  static String routeAuctionV1 = "/auctionV1";
  static String routeServices = "/services";
  static String routeMyProfile = "/myProfile";
  static String routeMyDashboard = "/myDashboard";
  static String routeAboutUsPage = "/aboutUsPage";
  static String routeMediaPage = "/mediaPage";
  static String routeFaqPage = "/faqPage";
  static String routeMuseumMobilePage = "/museumMobilePage";
  static String routeProductPage = "/productPage";
  static String routeProductPageV1 = "/productPageV1";
  static String routeProductPageMobileRegisterV1 = "/productPageMobileRegisterV1";
  static String routeProductBidNowPage = "/productBidNowPage";
  static String routeProductPageRegisterForm = "/productPageRegisterForm";
  static const String routeDefaultPage = '/homev1';
  static const String routeBuyPage = '/buyPage';
  static const String routeSellPage = '/sellPage';
  static const String routeBuyNowDetail = '/buyNowDetail';
  static const String routeEventsScreen = '/eventsScreen';
  static const String routeEventScreenV1 = '/EventScreenV1';
  static const String routeEventsReadMoreScreen = '/readMorePage';
  static const String routeHostAnEventScreen = '/hostAnEventScreen';
  static const String routeContactScreen = '/contactScreen';
  static const String routeFavoriteScreen = '/favoriteScreen';
  static const String routeAuctionViewAllListScreen = '/auctionViewAllListScreen';
  static const String routePrivacyPolicy = '/Privacy_Policy';
  static const String routeTermsAndConditions = '/termsAndConditions';
  static const String routeSellYourWatch = '/sellYourWatch';
  static const String routeForgetPasswordScreen = '/forgetPasswordScreen';
  // static const String productPageMobileRegister = '/productPageMobileRegister';


  ///pankaj v1 routes
  static const String routeZoomImageScreenBuyV1 = '/zoomImageScreenBuyV1';
  static String routeHomev1 = "/homev1";
  static String routeBuyScreenV1 = "/buyScreenV1";
  static String routeBuyFilterScreenV1 = "/filterScreenV1";
  static String routeBuyNowDetailsScreenV1 = "/buyNowDetailsScreenV1";
  static String routeMuseumScreenV1 = "/museumScreenV1";
  static String routeServicesScreenV1 = "/servicesScreenV1";
  static String routeContactScreenV1 = "/ContactScreenV1";

  static var appRoutes = [
    GetPage(name: routeSplash, page: () => const SplashScreen()),
    GetPage(name: routeSignUpStep1, page: () => const SignUpStep1Screen()),
    GetPage(name: routeLoginPage, page: () => const LoginScreen()),
    GetPage(name: routeLoginPageV1, page: () => const LoginScreenV1()),
    GetPage(
      name: routeProductPageRegisterFormV1,
      page: () => const ProductPageRegisterFormV1(),
    ),
    // GetPage(name: routeSignUpStep2, page: () => const SignUpStep2Screen()),
    GetPage(name: routeHome, page: () => const HomeScreen()),
    GetPage(name: routeAuction, page: () => const AuctionMobileScreen()),
    GetPage(name: routeAuctionV1, page: () => const AuctionMobileScreenV1()),
    GetPage(name: routeMyProfile, page: () => const MyProfileScreen()),
    GetPage(name: routeMyDashboard, page: () => const MyDashboardMobileScreen()),
    GetPage(name: routeAboutUsPage, page: () => const AboutUsScreen()),
    GetPage(name: routeMediaPage, page: () => const MediaScreen()),
    GetPage(name: routeFaqPage, page: () => const FaqScreen()),
    // GetPage(name: routeFaqPage, page: () =>  FAQPage()),

    GetPage(name: routeProductPage, page: () => const ProductPageMobileRegister()),
    GetPage(name: routeProductPageV1, page: () =>  ProductPageMobileRegisterScreenV1()),
    GetPage(name: routeProductPageMobileRegisterV1, page: () =>  ProductPageMobileRegisterScreenV1()),
    // GetPage(
    //     name: routeProductBidNowPage,
    //     page: () => const ProductPageMobileBidNow()),
    GetPage(name: routeProductPageRegisterForm, page: () => const ProductPageRegisterForm()),

    GetPage(name: routeSellPage, page: () => const SellScreen()),

    GetPage(
        name: routeEventsScreen,
        page: () => const EventScreen(),
        binding:EventBindingV1()

    ),

    GetPage(
        name: routeEventScreenV1,
        page: () =>  EventScreenV1(),
        binding:EventBindingV1()

    ),

    GetPage(name: routeEventsReadMoreScreen, page: () => const ReadMoreScreen()),
    GetPage(name: routeHostAnEventScreen, page: () => const HostAnEventScreen()),
    // name: routeHostAnEventScreen, page: () => const HostAnEventScreen1()),

    GetPage(name: routeFavoriteScreen, page: () => const FavoriteScreen()),
    GetPage(name: routeAuctionViewAllListScreen, page: () => const AuctionViewAllListScreen()),
    GetPage(name: routePrivacyPolicy, page: () => const PrivacyPolicyScreen()),
    GetPage(name: routeTermsAndConditions, page: () => const TermsAndConditionsScreen()),
    GetPage(name: routeSellYourWatch, page: () => const SellYourWatchScreen()),

    GetPage(name: routeForgetPasswordScreen, page: () => const ForgetPasswordScreen()),
    // GetPage(name: productPageMobileRegister, page: () => const ProductPageMobileRegister()),

    ///pankaj v1 routes
    GetPage(name: routeZoomImageScreenBuyV1, page: () =>  ZoomImageScreenBuyV1()),
    GetPage(name: routeHomev1, page: () =>  HomeScreenv1()),
    GetPage(name: routeBuyScreenV1,
        page: () =>  BuyScreenV1(),
        binding:BuyBindingV1()
    ),
    GetPage(name: routeBuyFilterScreenV1, page: () =>  BuyFilterScreenV1()),
    GetPage(name: routeBuyNowDetailsScreenV1, page: () =>  BuyNowDetailsScreenV1()),

    GetPage(
        name: routeMuseumScreenV1,
        page: () =>  MuseumScreenV1(),
        binding:MuseumBindingV1()
    ),
    GetPage(
        name: routeServicesScreenV1,
        page: () =>  ServicesScreenV1(),
        binding:ServiceBindingV1()
    ),
    GetPage(name: routeContactScreenV1, page: () =>  ContactScreenV1()),
  ];
}
