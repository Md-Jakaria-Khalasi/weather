import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';


class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _searchCtr = TextEditingController(text: "Dhaka");
  bool _loading = false;
  String? _error;
  String? _resolvedCity;

  //current

  double? _tempC;
  double? _windKph;
  int? _wCode;
  String? _wText;

  double? _hi, _lo;

  List<_Hourly> _hourlies = [];
  List<_Daily> _dailies = [];

  //--------netwoek-------------

  Future<({String? city, double? lat, double? lon})> geolaction(
    String city,
  ) async {
    try {
      final url = Uri.parse(
        "https://geocoding-api.open-meteo.com/v1/search?name=$city&count=1&format=json",
      );
      final res = await http.get(url);
      print("response : ${res.body}");

      if (res.statusCode != 200) throw ("Geocoding failed ${res.statusCode}");
      final dedata = jsonDecode(res.body) as Map<String, dynamic>;

      final result = (dedata['results'] as List?) ?? [];
      if (result.isEmpty) throw Exception("City Not Found");

      final m = result.first as Map<String, dynamic>;
      final lat = (m['latitude'] as num).toDouble();
      final lon = (m['longitude'] as num).toDouble();
      final name = "${m['name']}, ${m['country']}";

      print("lat: $lat , lon: $lon, name: $name");

      return (city: name, lat: lat, lon: lon);
    } catch (e) {
      throw Exception(e.toString());
    }
  }
  //https://api.open-meteo.com/v1/forecast?latitude=52.52&longitude=13.41&daily=temperature_2m_max,temperature_2m_min,sunset,sunrise&hourly=temperature_2m,weather_code,wind_speed_10m&current=temperature_2m,weather_code,wind_speed_10m&timezone=auto

  Future<void> _fetch(String city) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final getGeoData = await geolaction(city);

      final url = Uri.parse(
        "https://api.open-meteo.com/v1/forecast?"
        "latitude=${getGeoData.lat}&longitude=${getGeoData.lon}"
        "&daily=temperature_2m_max,temperature_2m_min,sunset,sunrise"
        "&hourly=temperature_2m,weather_code,wind_speed_10m"
        "&current=temperature_2m,weather_code,wind_speed_10m"
        "&forecast_days=10"
        "&timezone=auto",
      );

      final res = await http.get(url);
      print("Get weather data: ${res.body}");
      if (res.statusCode != 200) throw ("Geocoding failed ${res.statusCode}");
      final deData = jsonDecode(res.body) as Map<String, dynamic>;

      //---current-----

      final current = deData['current'] as Map<String, dynamic>;
      final tempC = (current['temperature_2m'] as num).toInt();
      final windKph = (current['wind_speed_10m'] as num).toDouble();
      final wCode = (current['weather_code'] as num).toInt();
      final wText = current['weather_code'].toString();

      //---hourly
      final hourly = (deData['hourly'] as Map<String, dynamic>);
      final hTimes = List<String>.from(hourly['time'] as List);
      final hTemps = List<num>.from(hourly['temperature_2m'] as List);
      final hCode = List<num>.from(hourly['weather_code'] as List);

      final outHourly = <_Hourly>[];
      for (var i = 0; i < hTimes.length; i++) {
        outHourly.add(
          _Hourly(
            DateTime.parse(hTimes[i]),
            (hTemps[i]).toDouble(),
            (hCode[i]).toInt(),
          ),
        );
      }

      //daily ----------
      final dailies = <_Daily>[];
      final daily = deData['daily'] as Map<String, dynamic>;
      final dTimes = List<String>.from((daily['time'] as List?) ?? []);
      final dMax = List<num>.from((daily['temperature_2m_max'] as List?) ?? []);
      final dMin = List<num>.from((daily['temperature_2m_min'] as List?) ?? []);
      final dLen = [dTimes.length, dMax.length, dMin.length].reduce((a, b) => a < b ? a : b);

      final outDaily = <_Daily> [];
      for(var i = 0; i<dLen; i++)
        {
          outDaily.add(_Daily((
              DateTime.parse(dTimes[i])),
              dMin[i].toDouble(),
              dMax[i].toDouble(),
          ));
        }


      setState(() {
        _resolvedCity = getGeoData.city;
        _tempC = tempC.toDouble();
        _wCode = wCode;
        _wText = codeToText(wCode);
        _windKph = windKph;
        _hourlies = outHourly;
        _dailies = outDaily;
      });
    } catch (e) {
      throw Exception(e.toString());
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  String codeToText(int? c) {
    if (c == null) return "--";
    if (c == 0) return "Clear Sky";
    if ([1, 2, 3].contains(c)) return "Mainly Clear";
    if ([45, 48].contains(c)) return "Fog";
    if ([51, 53, 55, 56, 57].contains(c)) return "Drizzle";
    if ([61, 63, 65, 66, 67].contains(c)) return "Rain";
    if ([80, 81, 82].contains(c)) return "Snow";
    if ([85, 86].contains(c)) return "Rain Showers";
    if (c == 95) return "Thunderstorm";
    if (c == 96) return "Hail";

    return "Cloudy";
  }

  IconData codeToIcon(int? c) {
    if (c == 0) return Icons.sunny;
    if ([1, 2, 3].contains(c)) return Icons.cloud_done_outlined;
    if ([45, 48].contains(c)) return Icons.foggy;
    if ([51, 53, 55, 56, 57].contains(c)) return Icons.grain_sharp;
    if ([61, 63, 65, 66, 67].contains(c)) return Icons.water_drop;
    if ([80, 81, 82].contains(c)) return Icons.deblur_rounded;
    if ([85, 86].contains(c)) return Icons.snowing;
    if (c == 95) return Icons.thunderstorm;
    if (c == 96) return Icons.thunderstorm;

    return Icons.cloud;
  }

  @override
  void initState() {
    // TODO: implement initState

    _fetch("Dhaka");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: ()=> _fetch(_searchCtr.text),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.blue, Colors.blueAccent, Colors.white70],
            ),
          ),
        
          child: SafeArea(
            child: ListView(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        style: TextStyle(color: Colors.white),
                        controller: _searchCtr,
                        onSubmitted: (v) => _fetch(v),
                        decoration: InputDecoration(
                          labelText: " Enter city ( e.g. Dhaka)",
                          labelStyle: TextStyle(color: Colors.white),
                    
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    FilledButton(
                      onPressed: _loading ? null : () => _fetch(_searchCtr.text),
                      child: Text("Go"),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                    
                if (_loading) const LinearProgressIndicator(),
                if (_error != null)
                  Text(_error!, style: TextStyle(color: Colors.red)),
                SizedBox(height: 10),
                    
                Column(
                  children: [
                    Text(
                      "Location",
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _resolvedCity ?? 'Bangladesh',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    
                    if (_tempC != null) ...[
                      Center(
                        child: Text(
                          "${_tempC!.toStringAsFixed(1)}°C",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 48,
                          ),
                        ),
                      ),
                    ],
                    
                  ],
                ),
                SizedBox(height: 50,),
                if (_windKph != null)
                  Card(
                      elevation: 0,
                      color: Colors.white,
                      child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text("Sunny conditions likely through today, wind up to ${_windKph}km/h"),
                  )
                  ),
                SizedBox(height: 10,),
                if(_hourlies.isNotEmpty)
                  Card(
                    color: Colors.white70,
                    child: SizedBox(
                      height: 100,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _hourlies.length,
                          itemBuilder: (_,_) => SizedBox(width: 12,),
                          separatorBuilder: (_,i){
                          final h = _hourlies[i];
                            final label = i== 0 ? "Now" : h.t.hour.toString();
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(label),
                                Icon(codeToIcon(h.code)),
                                Text("${h.temp.toStringAsFixed(0)}°C")
                              ],
                            );
                          },
                    
                      ),
                    ),
                  ),

                // Daily Forecast UI
                if (_dailies.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 20, bottom: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Next 10 Days",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),

                        ..._dailies.map((day) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SizedBox(
                                  width: 100,
                                  child: Text(
                                    DateFormat('EEEE').format(day.date),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),


                                Icon(Icons.cloud_queue, color: Colors.white70),


                                Row(
                                  children: [
                                    Text(
                                      "${day.tMax.round()}°",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 15),
                                    Text(
                                      "${day.tMin.round()}°",
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.6),
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Hourly {
  final DateTime t;
  final double temp;
  final int code;

  _Hourly(this.t, this.temp, this.code);
}

class _Daily {
  final DateTime date;
  final double tMin, tMax;

  _Daily(this.date, this.tMin, this.tMax);
}
