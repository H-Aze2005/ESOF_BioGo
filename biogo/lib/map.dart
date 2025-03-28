import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(41.1579, -8.6291), // Porto, Portugal
              initialZoom: 11,
              interactionOptions: const InteractionOptions(flags: ~InteractiveFlag.doubleTapZoom),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: ['a', 'b', 'c'],
                userAgentPackageName: 'dev.fleaflet.flutter_map.example',
              ),
              MarkerLayer(markers: [
                Marker(
                  point: LatLng(41.1783, -8.5958),
                  width: 60,
                  height: 60,
                  alignment: Alignment.centerLeft,
                  child: Icon(Icons.location_pin, size: 60, color: Colors.red)
                )
              ])
            ],
          ),
        ],
      ),
    );
  }
}
