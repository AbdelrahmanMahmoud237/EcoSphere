import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

// Top-level function required for background isolate
@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  // No initialize() needed in background isolate — only required in main isolate
  // for notification tap callbacks. show() works directly here.
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });
    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });
  }

  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  // Tracking state
  double speed = 0;
  double distanceM = 0;
  double motorizedDistanceM = 0;
  int seconds = 0;
  String mode = 'idle';
  double aiConfidence = 0.0;
  
  Position? anchorPos;
  Position? lastPos;

  // Accelerometer state
  final List<double> accelMagnitudes = [];
  double currentBounceVariance = 0.0;

  // Sensors subscription
  final accelSub = userAccelerometerEventStream(samplingPeriod: SensorInterval.gameInterval).listen((event) {
    final magnitude = math.sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
    accelMagnitudes.add(magnitude);
    if (accelMagnitudes.length > 50) accelMagnitudes.removeAt(0);
    
    if (accelMagnitudes.isNotEmpty) {
      final mean = accelMagnitudes.reduce((a, b) => a + b) / accelMagnitudes.length;
      final variance = accelMagnitudes.map((x) => math.pow(x - mean, 2)).reduce((a, b) => a + b) / accelMagnitudes.length;
      currentBounceVariance = variance;
    }
  });

  int _notifTick = 0; // throttle notification updates

  // Timer for duration
  final timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
    seconds++;
    _notifTick++;
    
    // Update notification every 5 seconds to avoid heads-up spam
    if (_notifTick % 5 == 0 && service is AndroidServiceInstance &&
        await service.isForegroundService()) {
      final double co2Earned = (distanceM / 1000) * 0.21;

      String emoji = '📍';
      if (mode == 'walking') emoji = '🚶';
      if (mode == 'cycling') emoji = '🚴';
      if (mode == 'motorized') emoji = '🚗';
      if (mode == 'spoofed') emoji = '⚠️';

      final String modeLabel = mode == 'walking' ? 'Walking'
          : mode == 'cycling' ? 'Cycling'
          : mode == 'motorized' ? 'Driving'
          : mode == 'spoofed' ? 'Spoofing?'
          : 'Tracking';

      final String timeLabel =
          '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

      // DEFAULT importance is required for HyperOS to surface in the capsule.
      // onlyAlertOnce=true prevents sound/vibration on subsequent updates.
      flutterLocalNotificationsPlugin.show(
        id: 888,
        title: 'EcoSphere — $emoji $modeLabel',
        body: '${(distanceM / 1000).toStringAsFixed(2)} km  ·  🌱 +${co2Earned.toStringAsFixed(3)} kg CO₂',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'ecosphere_tracking',
            'Background Tracking',
            channelDescription: 'Live tracking status',
            icon: '@mipmap/ic_launcher',
            ongoing: true,
            autoCancel: false,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            category: AndroidNotificationCategory.navigation,
            color: const Color(0xFF10B981),
            channelShowBadge: false,
            onlyAlertOnce: true,
            styleInformation: BigTextStyleInformation(
              '$emoji  ${(distanceM / 1000).toStringAsFixed(2)} km  ·  ⏱ $timeLabel\n'
              '🌱  +${co2Earned.toStringAsFixed(3)} kg CO₂ saved vs. driving',
              contentTitle: 'EcoSphere Active',
            ),
          ),
        ),
      );
    }

    // Broadcast state to UI isolate
    service.invoke('update', {
      'speed': speed,
      'distanceM': distanceM,
      'motorizedDistanceM': motorizedDistanceM,
      'seconds': seconds,
      'mode': mode,
      'aiConfidence': aiConfidence,
    });
  });

  // GPS subscription
  final posSub = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 2),
  ).listen((pos) {
    if (pos.accuracy > 20.0) return;
    
    speed = pos.speed * 3.6;
    
    if (anchorPos == null) {
      anchorPos = pos;
      lastPos = pos;
      return;
    }

    double displacement = Geolocator.distanceBetween(
      anchorPos!.latitude, anchorPos!.longitude, pos.latitude, pos.longitude);

    lastPos = pos;

    if (displacement < 2.5) {
       if (speed < 1.0) {
         mode = 'idle';
         aiConfidence = 0.0;
       }
       return; 
    }
    
    anchorPos = pos;
    
    if (speed > 2.0 && currentBounceVariance < 0.5) {
       if (speed < 15.0) {
         mode = 'spoofed';
         aiConfidence = 0.95;
       } else {
         mode = 'motorized';
         motorizedDistanceM += displacement;
         aiConfidence = 0.90;
       }
    } else if (speed < 8 && currentBounceVariance > 1.0) {
       mode = 'walking';
       distanceM += displacement;
       aiConfidence = math.min(1.0, 0.5 + (currentBounceVariance / 15.0));
    } else if (speed < 25 && currentBounceVariance > 0.5) {
       mode = 'cycling';
       distanceM += displacement;
       aiConfidence = math.min(1.0, 0.6 + (currentBounceVariance / 20.0));
    } else {
       mode = 'motorized';
       motorizedDistanceM += displacement;
       aiConfidence = 0.85;
    }
  });
}

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'ecosphere_tracking',
    'Background Tracking',
    description: 'Live tracking status',
    // DEFAULT importance so HyperOS shows the notification in the capsule area
    importance: Importance.defaultImportance,
    playSound: false, // no sound on channel — onlyAlertOnce handles individual updates
  );

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  if (Platform.isAndroid) {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false,
      isForegroundMode: true,
      notificationChannelId: 'ecosphere_tracking',
      initialNotificationTitle: 'EcoSphere Tracking',
      initialNotificationContent: 'Initializing...',
      foregroundServiceNotificationId: 888,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onStart,
      onBackground: (ServiceInstance service) {
        return true;
      },
    ),
  );
}

