import 'package:flutter/material.dart';
import 'package:weather_app/utilities/constants.dart';
import 'package:weather_app/services/weather.dart';
import 'city_screen.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key, this.locationWeather});

  final dynamic locationWeather;

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  WeatherModel weather = WeatherModel();
  int? temperature;
  String weatherIcon = '☀️';
  String cityName = '';
  String weatherMessage = '';
  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    updateUI(widget.locationWeather);
  }

  void updateUI(dynamic weatherData) {
    setState(() {
      isLoading = false;
      errorMessage = null;
      
      if (weatherData == null) {
        temperature = null;
        weatherIcon = '❌';
        weatherMessage = 'Unable to get weather data';
        cityName = '';
        errorMessage = 'Failed to fetch weather. Please try again.';
        return;
      }

      try {
        double temp = weatherData['main']?['temp'] ?? 0.0;
        temperature = temp.toInt();
        var condition = weatherData['weather']?[0]?['id'] ?? 800;
        weatherIcon = weather.getWeatherIcon(condition);
        weatherMessage = weather.getMessage(temperature!);
        cityName = weatherData['name'] ?? 'Unknown';
      } catch (e) {
        temperature = null;
        weatherIcon = '❌';
        weatherMessage = 'Error parsing weather data';
        cityName = '';
        errorMessage = 'Invalid weather data received.';
      }
    });
  }

  Future<void> _refreshLocationWeather() async {
    if (!mounted) return;
    
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    var weatherData = await weather.getLocationWeather();
    
    if (!mounted) return;
    
    updateUI(weatherData);

    if (weatherData == null) {
      _showErrorSnackBar('Location access denied or unavailable. Please enable location services.');
    }
  }

  Future<void> _getCityWeather() async {
    if (!mounted) return;
    
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final typedName = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return CityScreen();
        },
      ),
    );

    if (!mounted) return;

    if (typedName != null && typedName.trim().isNotEmpty) {
      var weatherData = await weather.getCityWeather(typedName.trim());
      updateUI(weatherData);

      if (weatherData == null) {
        _showErrorSnackBar('City not found. Please check the spelling and try again.');
      }
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[700],
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('images/location_background.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
                Colors.white.withValues(alpha: 0.8), BlendMode.dstATop),
          ),
        ),
        constraints: BoxConstraints.expand(),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Top buttons row
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isLoading ? null : _refreshLocationWeather,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: isLoading
                              ? SizedBox(
                                  width: 30,
                                  height: 30,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : Icon(
                                  Icons.near_me,
                                  size: 40.0,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isLoading ? null : _getCityWeather,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.location_city,
                            size: 40.0,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Main weather display
              Expanded(
                child: Center(
                  child: isLoading
                      ? SpinKitDoubleBounce(
                          color: Colors.white,
                          size: 80.0,
                        )
                      : temperature != null
                          ? Padding(
                              padding: EdgeInsets.only(left: 20.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    '$temperature°',
                                    style: kTempTextStyle.copyWith(
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          offset: Offset(2, 2),
                                          blurRadius: 4,
                                          color: Colors.black26,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(top: 10.0),
                                    child: Text(
                                      weatherIcon,
                                      style: kConditionTextStyle.copyWith(
                                        fontSize: 80,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  weatherIcon,
                                  style: TextStyle(fontSize: 80),
                                ),
                                SizedBox(height: 20),
                                Text(
                                  errorMessage ?? 'No weather data',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontFamily: 'Spartan MB',
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                ),
              ),

              // Bottom message
              Padding(
                padding: EdgeInsets.only(right: 20.0, bottom: 30.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (errorMessage != null)
                      Padding(
                        padding: EdgeInsets.only(bottom: 10.0),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 15, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.red[700]?.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            errorMessage!,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontFamily: 'Spartan MB',
                            ),
                          ),
                        ),
                      ),
                    if (cityName.isNotEmpty && temperature != null)
                      Text(
                        '$weatherMessage in $cityName',
                        textAlign: TextAlign.right,
                        style: kMessageTextStyle.copyWith(
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              offset: Offset(2, 2),
                              blurRadius: 4,
                              color: Colors.black26,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
