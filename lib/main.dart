import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void main() {
  runApp(const DavincoRide());
}

class DavincoRide extends StatelessWidget {
  const DavincoRide({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Davinco Ride',
      home: WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Davinco Ride')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_taxi, size: 50, color: Colors.blue),
            const SizedBox(height: 15),
            const Text(
              'Welcome to davinco ride',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                // debugPrint('Passenger button pressed');
                // print('PAssenger button pressed');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      debugPrint('Step 2, Opening Passenger button pressed');

                      return const PassengerDashboard();
                    },
                  ),
                );
              },
              child: Text('Passenger'),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return const DriverDashboard(
                        pickup: 'Asaba',
                        destination: 'Warri',
                      );
                    },
                  ),
                );
              },
              child: Text('Driver'),
            ),
          ],
        ),
      ),
    );
  }
}

class PassengerDashboard extends StatefulWidget {
  const PassengerDashboard({super.key});

  @override
  State<PassengerDashboard> createState() => _PassengerDashboardState();
}

class _PassengerDashboardState extends State<PassengerDashboard> {
  String? bookedPickup;
  String? bookedDestination;
  Position? currentPosition;

  String rideStatus = 'No Ride Requested';
  bool hasRequestRide = false;
  final formKey = GlobalKey<FormState>();
  final pickupController = TextEditingController();
  final destinationController = TextEditingController();

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();

    super.dispose();
  }

  Future<void> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      return;
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    Position position = await Geolocator.getCurrentPosition();

    setState(() {
      currentPosition = position;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Passenger Dashboard')),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text('Book Your Ride'),
                  SizedBox(
                    height: 300,
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(6.2, 6.7),
                        initialZoom: 13,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png?key=cb1_5v8t_1_f23533f8d211d6641bcacf03',
                          userAgentPackageName: 'com.example.davinco_ride',
                        ),
                        RichAttributionWidget(
                          attributions: [
                            TextSourceAttribution('OpenStreetMap contributors'),
                          ],
                        ),
                      ],
                    ),
                  ),

                  ElevatedButton(
                    onPressed: getCurrentLocation,
                    child: const Text('Use my current location'),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: pickupController,
                    decoration: InputDecoration(
                      labelText: 'Pickup Location',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'fill in the Pick up location';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 15),
                  TextFormField(
                    controller: destinationController,
                    decoration: InputDecoration(
                      labelText: 'Destination',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your destination';
                      }
                      return null;
                    },
                  ),
                  ElevatedButton(
                    onPressed: hasRequestRide
                        ? null
                        : () {
                            if (formKey.currentState!.validate()) {
                              setState(() {
                                bookedDestination = destinationController.text
                                    .trim();
                                bookedPickup = pickupController.text.trim();
                                rideStatus = 'Ride Requested';
                                hasRequestRide = true;
                              });
                            }
                          },
                    child: Text('Request Ride'),
                  ),
                  Column(
                    children: [
                      // Text('Request Ride'),
                      SizedBox(height: 0),
                      if (bookedPickup != null &&
                          bookedDestination != null) ...[
                        SizedBox(height: 20),
                        Text('Ride Request Submitted'),
                        if (rideStatus != 'Ride Cancelled')
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                rideStatus = 'Ride Cancelled';
                              });
                            },
                            child: Text('Cancel Ride'),
                          ),
                        Text('Pickup: ${bookedPickup}'),
                        Text('Destination: ${bookedDestination}'),
                        if (rideStatus != 'Ride Cancelled')
                          ElevatedButton(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) {
                                    return DriverDashboard(
                                      pickup: bookedPickup!,
                                      destination: bookedDestination!,
                                    );
                                  },
                                ),
                              );
                              if (result == 'accepted') {
                                setState(() {
                                  rideStatus = 'Driver Accepted Your Request';
                                });
                              } else if (result == 'reject') {
                                setState(() {
                                  rideStatus = 'Driver Rejected Your Request';
                                });
                              }
                            },
                            child: Text('View Driver Request'),
                          ),
                        Text('Ride Status: $rideStatus'),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DriverDashboard extends StatefulWidget {
  final String pickup;
  final String destination;
  const DriverDashboard({
    super.key,
    required this.pickup,
    required this.destination,
  });
  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  // bool isAccepted =false;
  // String rideStatus = 'Waiting for Driver';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome to driver Dashboard')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Welcome to Driver Dashboard'),
            Text('Pickup: ${widget.pickup}'),
            Text('Destination: ${widget.destination}'),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, 'accepted');
              },
              child: const Text('Accept Ride'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, 'reject');
              },
              child: Text('Reject Ride'),
            ),
          ],
        ),
      ),
    );
  }
}

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Davinco Ride Map')),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(6.2, 6.7),
          initialZoom: 13,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png?key=cb1_5v8t_1_f23533f8d211d6641bcacf03',
            userAgentPackageName: 'com.example.davinco_ride',
          ),
          RichAttributionWidget(
            attributions: [
              TextSourceAttribution('© OpenStreetMap contributors, © CARTO'),
            ],
          ),
        ],
      ),
    );
  }
}
