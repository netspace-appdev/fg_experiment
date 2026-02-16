import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class YouTubeFailSafeController extends GetxController {
  final RxBool isLoading = true.obs;
  final RxBool hasError = false.obs;
  final RxBool isOffline = false.obs;
  final RxString errorMessage = ''.obs;
  
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  
  @override
  void onInit() {
    super.onInit();
    _initializeConnectivityMonitoring();
    _checkInitialConnectivity();
  }

  @override
  void onClose() {
    _connectivitySubscription?.cancel();
    super.onClose();
  }

  void _initializeConnectivityMonitoring() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) {
      _handleConnectivityChange(results);
    });
  }

  Future<void> _checkInitialConnectivity() async {
    try {
      final connectivityResults = await Connectivity().checkConnectivity();
      _handleConnectivityChange(connectivityResults);
    } catch (e) {
      debugPrint('Error checking initial connectivity: $e');
      isOffline.value = true;
      hasError.value = true;
      errorMessage.value = 'Unable to check network connection';
    }
  }

  void _handleConnectivityChange(List<ConnectivityResult> results) {
    final hasConnection = results.any((result) => 
      result == ConnectivityResult.mobile || 
      result == ConnectivityResult.wifi ||
      result == ConnectivityResult.ethernet
    );

    if (!hasConnection) {
      isOffline.value = true;
      hasError.value = true;
      errorMessage.value = 'No internet connection';
      isLoading.value = false;
    } else {
      // Connection restored
      if (isOffline.value) {
        isOffline.value = false;
        hasError.value = false;
        retryLoadVideo();
      }
    }
  }

  Future<bool> verifyInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('youtube.com').timeout(
        const Duration(seconds: 5),
      );
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    } on TimeoutException catch (_) {
      return false;
    } catch (e) {
      debugPrint('Error verifying internet: $e');
      return false;
    }
  }

  void retryLoadVideo() {
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';
  }

  void setLoading(bool loading) {
    isLoading.value = loading;
  }

  void setError(String message) {
    hasError.value = true;
    errorMessage.value = message;
    isLoading.value = false;
  }

  void clearError() {
    hasError.value = false;
    errorMessage.value = '';
  }
}

