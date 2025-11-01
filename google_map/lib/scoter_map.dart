import 'dart:async';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPage extends StatefulWidget {
  MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final googleMap = Completer<GoogleMapController>();
  late Set<Marker> _markers = {};
  final Set<Polyline> _polines = <Polyline>{};

  StreamSubscription? _positionStream;
  MapType mapType = MapType.normal;
  CameraPosition? cameraPosition;
  LatLng? _currentLocation;
  LatLng? _endLocation;

  @override
  void initState() {
    super.initState();
    checkPermission();
    _initializeMarkers();
  }

  Future<void> latLngToAddress(LatLng latLng) async {
    await placemarkFromCoordinates(latLng.latitude, latLng.longitude);
  }

  Future<void> updateMarkersAndCamera(Position position) async {
    final target = LatLng(position.latitude, position.longitude);
    final controller = await googleMap.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: target, zoom: 20)),
    );
    setState(() {
      _markers.add(Marker(markerId: MarkerId("car"), position: target));
    });
    latLngToAddress(target);
  }

  void startStreamLocation() {
    _positionStream = Geolocator.getPositionStream().listen((position) {
      updateMarkersAndCamera(position);
    });
  }

  void stopLocation() {
    setState(() {
      _polines.clear();
      _positionStream?.cancel();
    });
  }

  Future<void> checkPermission() async {
    final status = await Geolocator.checkPermission();

    if (status == LocationPermission.denied) {
      await Geolocator.requestPermission();
      return;
    }

    if (status == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      return;
    }

    final position = await Geolocator.getCurrentPosition();
    final target = LatLng(position.latitude, position.longitude);

    setState(() {
      cameraPosition = CameraPosition(target: target, zoom: 16);
      _markers.add(
        Marker(
          position: target,
          markerId: MarkerId('current'),
          infoWindow: InfoWindow(title: 'Current'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
        ),
      );
      _currentLocation = target;
    });
  }

  Future<void> getPoliline() async {
    final polyline = PolylinePoints(
      apiKey: "AIzaSyBbsdssB1T_BiP8NAQHTMkoQclo-IwVr0o",
    );

    if (_currentLocation != null && _endLocation != null) {
      final request = RoutesApiRequest(
        origin: PointLatLng(
          _currentLocation!.latitude,
          _currentLocation!.longitude,
        ),
        destination: PointLatLng(
          _endLocation!.latitude,
          _endLocation!.longitude,
        ),
      );

      final response = await polyline.getRouteBetweenCoordinatesV2(
        request: request,
      );

      if (response.routes.isNotEmpty) {
        final route = response.routes.first;

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          backgroundColor: Colors.white,
          builder: (context) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Route Information',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          Icon(Icons.timer, color: Colors.blue),
                          SizedBox(height: 5),
                          Text('${route.durationMinutes} min'),
                        ],
                      ),
                      Column(
                        children: [
                          Icon(Icons.map, color: Colors.green),
                          SizedBox(height: 5),
                          Text('${route.distanceMeters} m'),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      startStreamLocation();
                    },
                    icon: Icon(Icons.navigation),
                    label: Text('Start Navigation'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            );
          },
        );

        final points = route.polylinePoints!
            .map((value) => LatLng(value.latitude, value.longitude))
            .toList();

        _polines.add(
          Polyline(
            polylineId: PolylineId('polyline'),
            points: points,
            color: Colors.red,
          ),
        );

        setState(() {});
      }
    }
  }

  void _initializeMarkers() {
    final List<Map<String, dynamic>> markerData = [
      {
        'id': 'scooter_1',
        'position': LatLng(32.5569, 35.8499),
        'title': 'Scooter #1',
        'snippet': 'Near Irbid City Center',
      },
      {
        'id': 'scooter_2',
        'position': LatLng(32.5528, 35.8676),
        'title': 'Scooter #2',
        'snippet': 'Next to Arabella Mall',
      },
      {
        'id': 'scooter_3',
        'position': LatLng(32.5454, 35.8639),
        'title': 'Scooter #3',
        'snippet': 'Near City Center Mall',
      },
      {
        'id': 'scooter_4',
        'position': LatLng(32.5520, 35.8452),
        'title': 'Scooter #4',
        'snippet': 'At Thaqafa Circle',
      },
      {
        'id': 'scooter_5',
        'position': LatLng(32.5373, 35.8553),
        'title': 'Scooter #5',
        'snippet': 'Near Yarmouk University',
      },
    ];

    _markers = markerData.map((data) {
      return Marker(
        markerId: MarkerId(data['id']),
        position: data['position'],
        infoWindow: InfoWindow(title: data['title'], snippet: data['snippet']),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        onTap: () {
          setState(() {
            _endLocation = data['position'];
          });
          debugPrint('Tapped ${data['title']} — $_endLocation');
          // Optionally call polyline here:
          // getPolyline();
        },
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = (cameraPosition == null);
    return Scaffold(
      floatingActionButton: isLoading
          ? null
          : Padding(
              padding: EdgeInsets.only(top: 730, right: 100),
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: getPoliline,
                    child: Text('Get Polyline', style: TextStyle(fontSize: 30)),
                  ),

                  ElevatedButton(
                    onPressed: stopLocation,
                    child: Text('cansle trip', style: TextStyle(fontSize: 30)),
                  ),
                ],
              ),
            ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : GoogleMap(
              myLocationButtonEnabled: false,
              initialCameraPosition: cameraPosition!,
              onTap: (target) {
                setState(() => _endLocation = target);
              },
              markers: _markers,
              polylines: _polines,
              mapType: mapType,
              onMapCreated: (controller) => googleMap.complete(controller),
            ),
    );
  }
}
