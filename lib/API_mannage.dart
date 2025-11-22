// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';
//
// class ApiServices1{
//   Future<({String? city, double? lat, double? lon})> geolaction(
//       String city,
//       ) async {
//     try {
//       final url = Uri.parse(
//         "https://geocoding-api.open-meteo.com/v1/search?name=$city&count=1&format=json",
//       );
//       final res = await http.get(url);
//       print("response : ${res.body}");
//
//       if (res.statusCode != 200) throw ("Geocoding failed ${res.statusCode}");
//       final dedata = jsonDecode(res.body) as Map<String, dynamic>;
//
//       final result = (dedata['results'] as List?) ?? [];
//       if (result.isEmpty) throw Exception("City Not Found");
//
//       final m = result.first as Map<String, dynamic>;
//       final lat = (m['latitude'] as num).toDouble();
//       final lon = (m['longitude'] as num).toDouble();
//       final name = "${m['name']}, ${m['country']}";
//
//       print("lat: $lat , lon: $lon, name: $name");
//
//       return (city: name, lat: lat, lon: lon);
//     } catch (e) {
//       throw Exception(e.toString());
//     }
//   }
//   //https://api.open-meteo.com/v1/forecast?latitude=52.52&longitude=13.41&daily=temperature_2m_max,temperature_2m_min,sunset,sunrise&hourly=temperature_2m,weather_code,wind_speed_10m&current=temperature_2m,weather_code,wind_speed_10m&timezone=auto
//
//   Future<void> _fetch(String city) async {
//     setState(() {
//       loading = true;
//       error = null;
//     });
//     try {
//       final getGeoData = await geolaction(city);
//
//       final url = Uri.parse(
//         "https://api.open-meteo.com/v1/forecast?"
//             "latitude=${getGeoData.lat}&longitude=${getGeoData.lon}"
//             "&daily=temperature_2m_max,temperature_2m_min,sunset,sunrise"
//             "&hourly=temperature_2m,weather_code,wind_speed_10m"
//             "&current=temperature_2m,weather_code,wind_speed_10m"
//             "&timezone=auto",
//       );
//
//       final res = await http.get(url);
//       print("Get weather data: ${res.body}");
//       if (res.statusCode != 200) throw ("Geocoding failed ${res.statusCode}");
//       final deData = jsonDecode(res.body) as Map<String, dynamic>;
//
//       //---current-----
//
//       final current = deData['current'] as Map<String, dynamic>;
//       final tempC = (current['temperature_2m'] as num).toInt();
//       final windKph = (current['wind_speed_10m'] as num).toDouble();
//       final wCode = (current['weather_code'] as num).toInt();
//       final wText = current['weather_code'].toString();
//
//       //---hourly
//       final hourly = (deData['hourly'] as Map<String, dynamic>);
//       final hTimes = List<String>.from(hourly['time'] as List);
//       final hTemps = List<num>.from(hourly['temperature_2m'] as List);
//       final hCode = List<num>.from(hourly['weather_code'] as List);
//
//       final outHourly = <Hourly>[];
//       for (var i = 0; i < hTimes.length; i++) {
//         outHourly.add(
//           Hourly(
//             DateTime.parse(hTimes[i]),
//             (hTemps[i]).toDouble(),
//             (hCode[i]).toInt(),
//           ),
//         );
//       }
//
// }
