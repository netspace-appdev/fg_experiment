import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:shaerylproject/utils/theme_data/string_file.dart';

class TermsAndConditionsController extends GetxController {
  List<Map<String, dynamic>> termsAndConditionsListData = [
    {
      "text": StringFile.general.toUpperCase(),
      "text1": StringFile.generalListData,
    },
    {
      "text": StringFile.aboutUs.toUpperCase(),
      "text1": StringFile.aboutUsListData,
    },
    {
      "text": StringFile.accessingOurSite,
      "text1": StringFile.accessingOurSiteListData,
    },
    {
      "text": StringFile.yourEligibility,
      "text1": StringFile.yourEligibilityListData,
    },
    {
      "text": StringFile.intellectualProperty,
      "text1": StringFile.intellectualPropertyListData,
    },
    {
      "text": StringFile.liabilityAndRelianceOnSitesInformation,
      "text1": StringFile.liabilityAndRelianceOnSitesInformationListData,
    },
    {
      "text": StringFile.yourInformationAndUseDetails,
      "text1": StringFile.yourInformationAndUseDetailsListData,
    },
    {
      "text": StringFile.transactionsAtOurSite,
      "text1": StringFile.transactionsAtOurSiteListData,
    },
    {
      "text": StringFile.materialsUploadedToOurSite,
      "text1": StringFile.materialsUploadedToOurSiteLIstData,
    },
    {
      "text": StringFile.linksToOurSite,
      "text1": StringFile.linksToOurSiteListData,
    },
    {
      "text": StringFile.linksFromOurSite,
      "text1": StringFile.linksFromOurSiteListData,
    },
    {
      "text": StringFile.applicableLawAndDisputeResolution,
      "text1": StringFile.applicableLawAndDisputeResolutionListData,
    },
    {
      "text": StringFile.tradeMarks,
      "text1": StringFile.tradeMarksListData,
    },
    {
      "text": StringFile.miscellaneous,
      "text1": StringFile.miscellaneousListData,
    },
    {
      "text": StringFile.siteSecurity,
      "text1": StringFile.siteSecurityListData,
    },
    {
      "text": StringFile.yourQueries,
      "text1": StringFile.yourQueriesListData,
    },
  ];
  List<Map<String, dynamic>> connectWithUsList = [
    {
      "title": StringFile.generalInquiries,
      "emailId": StringFile.emailId,
    },
    {
      "title": StringFile.consignment,
      "emailId": StringFile.salesEmailId,
    },
    {
      "title": StringFile.auction,
      "emailId": StringFile.inTheEvent1,
    },
    {
      "title": StringFile.watchServicing,
      "emailId": StringFile.emailId,
    },
    {
      "title": StringFile.events,
      "emailId": StringFile.eventsEmailId,
    },
  ];
  TextEditingController emailController = TextEditingController();
}
