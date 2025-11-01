// import 'dart:async';
// import 'package:flutter_polyline_points/flutter_polyline_points.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';

// class MapPage extends StatefulWidget {
//   MapPage({super.key});
//   @override
//   State<MapPage> createState() => _MapPageState();
// }

// class _MapPageState extends State<MapPage> {
//   StreamSubscription? _positionStream;

//   void initState() {
//     super.initState();
//     checkPermission();
//     _initializeMarkers();
//   }

//   latLngToAddress(LatLng latLng) async {
//     final place = await placemarkFromCoordinates(
//       latLng.latitude,
//       latLng.longitude,
//     );
//   }

//   updateMarkersAndCamera(Position position) async {
//     final target = LatLng(position.latitude, position.longitude);
//     final controller = await googleMap.future;
//     await controller.animateCamera(
//       CameraUpdate.newCameraPosition(CameraPosition(target: target, zoom: 20)),
//     );
//     setState(() {
//       _markers.add(Marker(markerId: MarkerId("car"), position: target));
//     });

//     latLngToAddress(target);
//   }

//   startStreamLocation() async {
//     _positionStream = Geolocator.getPositionStream().listen((posstion) {
//       updateMarkersAndCamera(posstion);
//     });
//   }

//   stopLocation() async {
//     if (_positionStream != null) {
//       _positionStream!.cancel();
//     }
//   }

//   checkPermission() async {
//     final status = await Geolocator.checkPermission();
//     if (status == LocationPermission.denied) {
//       await Geolocator.requestPermission();
//       return;
//     }
//     if (status == LocationPermission.deniedForever) {
//       await Geolocator.openAppSettings();
//       return;
//     }
//     final position = await Geolocator.getCurrentPosition();
//     final target = LatLng(position.latitude, position.longitude);

//     setState(() {
//       cameraPosition = CameraPosition(target: target, zoom: 16);
//       _markers.add(
//         Marker(
//           position: target,
//           markerId: MarkerId('current'),
//           infoWindow: InfoWindow(title: 'current'),
//           icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
//         ),
//       );
//       _currentLocation = target;
//     });
//   }

//   getPoliline() async {
//     final polyline = PolylinePoints(
//       apiKey: "AIzaSyBbsdssB1T_BiP8NAQHTMkoQclo-IwVr0o",
//     );
//     if (_currentLocation != null && _endLocation != null) {
//       final request = RoutesApiRequest(
//         origin: PointLatLng(
//           _currentLocation!.latitude,
//           _currentLocation!.longitude,
//         ),
//         destination: PointLatLng(
//           _endLocation!.latitude,
//           _endLocation!.longitude,
//         ),
//       );

//       final response = await polyline.getRouteBetweenCoordinatesV2(
//         request: request,
//       );
//       // print(response.errorMessage);
//       if (response.routes.isNotEmpty) {
//         final route = response.routes.first;

//         showModalBottomSheet(
//           context: context,
//           isScrollControlled: true,
//           builder: (context) {
//             return Padding(
//               padding: EdgeInsets.only(
//                 bottom: MediaQuery.of(context).viewInsets.bottom,
//                 left: 20,
//                 right: 20,
//                 top: 20,
//               ),
//               child: Container(
//                 height: 200,
//                 child: Column(
//                   children: [
//                     Text('time: ${route.durationMinutes} min'),
//                     Text('distance: ${route.distanceMeters} m'),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//         //
//         final polylinePoints = route.polylinePoints;
//         final points = polylinePoints!
//             .map((value) => LatLng(value.latitude, value.longitude))
//             .toList();
//         _polines.add(
//           Polyline(
//             polylineId: PolylineId('polyline'),
//             points: points,
//             color: Colors.red,
//           ),
//         );
//         setState(() {});
//       } else {
//         print('no routes ');
//       }
//     } else {
//       print('please select a location');
//     }
//   }

//   late Set<Marker> _markers = {};

//   void _initializeMarkers() {
//     final List<Map<String, dynamic>> markerData = [
//       {
//         'id': 'scooter_1',
//         'position': LatLng(32.5569, 35.8499),
//         'title': 'Scooter #1',
//         'snippet': 'Near Irbid City Center',
//       },
//       {
//         'id': 'scooter_2',
//         'position': LatLng(32.5528, 35.8676),
//         'title': 'Scooter #2',
//         'snippet': 'Next to Arabella Mall',
//       },
//       {
//         'id': 'scooter_3',
//         'position': LatLng(32.5454, 35.8639),
//         'title': 'Scooter #3',
//         'snippet': 'Near City Center Mall',
//       },
//       {
//         'id': 'scooter_4',
//         'position': LatLng(32.5520, 35.8452),
//         'title': 'Scooter #4',
//         'snippet': 'At Thaqafa Circle',
//       },
//       {
//         'id': 'scooter_5',
//         'position': LatLng(32.5373, 35.8553),
//         'title': 'Scooter #5',
//         'snippet': 'Near Yarmouk University',
//       },
//     ];

//     _markers = markerData.map((data) {
//       return Marker(
//         markerId: MarkerId(data['id']),
//         position: data['position'],
//         infoWindow: InfoWindow(title: data['title'], snippet: data['snippet']),
//         icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
//         onTap: () {
//           setState(() {
//             _endLocation = data['position'];
//           });
//           debugPrint('Tapped ${data['title']} — $_endLocation');
//           // Optionally call polyline here:
//           // getPolyline();
//         },
//       );
//     }).toSet();
//   }

//   final googleMap = Completer<GoogleMapController>();
//   MapType mapType = MapType.normal;
//   CameraPosition? cameraPosition;
//   StreamSubscription? streamingPostion;
//   LatLng? _currentLocation;
//   LatLng? _endLocation;
//   final Set<Polyline> _polines = <Polyline>{};

//   @override
//   Widget build(BuildContext context) {
//     final isLoading = (cameraPosition == null);
//     return Scaffold(
//       floatingActionButton: isLoading
//           ? null
//           : Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 // FloatingActionButton(
//                 //   onPressed: () async {
//                 //     final controller = await googleMap.future;
//                 //     await controller.animateCamera(
//                 //       CameraUpdate.newCameraPosition(
//                 //         CameraPosition(
//                 //           target: LatLng(31.940960, 35.888723),
//                 //           zoom: 16,
//                 //         ),
//                 //       ),
//                 //     );
//                 //   },
//                 //   child: Icon(Icons.location_city),
//                 // ),
//                 // SizedBox(width: 20),
//                 // FloatingActionButton(
//                 //   onPressed: () async {
//                 //     if (mapType == MapType.satellite) {
//                 //       setState(() {
//                 //         mapType = MapType.normal;
//                 //       });
//                 //     } else {
//                 //       setState(() {
//                 //         mapType = MapType.satellite;
//                 //       });
//                 //     }
//                 //   },
//                 //   child: Icon(Icons.map),
//                 // ),
//                 // SizedBox(width: 20),
//                 // FloatingActionButton(
//                 //   onPressed: () async {
//                 //     checkPermission();
//                 //   },
//                 //   child: Icon(Icons.my_location),
//                 // ),
//                 // ElevatedButton(
//                 //   onPressed: () {
//                 //     startStreamLocation();
//                 //   },
//                 //   child: Text('start', style: TextStyle(fontSize: 30)),
//                 // ),
//                 // SizedBox(width: 50),
//                 // ElevatedButton(
//                 //   onPressed: () {
//                 //     stopStreamLocation();
//                 //   },
//                 //   child: Text('stop', style: TextStyle(fontSize: 30)),
//                 // ),
//                 // ElevatedButton(
//                 //   onPressed: () {
//                 //     addressToLatLng();
//                 //   },
//                 //   child: Text('get locations', style: TextStyle(fontSize: 30)),
//                 // ),
//                 ElevatedButton(
//                   onPressed: () {
//                     getPoliline();
//                   },
//                   child: Text('get polyline', style: TextStyle(fontSize: 30)),
//                 ),
//               ],
//             ),
//       body: isLoading
//           ? Center(child: CircularProgressIndicator())
//           : GoogleMap(
//               myLocationButtonEnabled: false,
//               initialCameraPosition: cameraPosition!,
//               onTap: (target) {
//                 setState(() {
//                   _endLocation = target;
//                 });
//               },
//               markers: _markers,
//               polylines: _polines,
//               mapType: mapType,
//               onMapCreated: (controller) {
//                 googleMap.complete(controller);
//               },
//             ),
//     );
//   }
// }
