// =============================================================================
//  VISTA DE HOY: Pronóstico por horas
//  Aquí mostramos una lista con lo que pasará en las próximas 24 horas.
// =============================================================================

import 'package:flutter/material.dart';
// 'intl' es una librería para manejar fechas de forma fácil (como el formato 24h).
import 'package:intl/intl.dart';
import 'weather_data.dart';
import 'weather_chart.dart';
import 'package:medium_weather_app/theme/app_theme.dart';

class TodayView extends StatelessWidget {
  final String locationName;
  final List<HourlyWeather> hourlyData;

  const TodayView({
    super.key,
    required this.locationName,
    required this.hourlyData,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final filteredHourly = hourlyData
        .where((h) => h.time.isAfter(now.subtract(const Duration(hours: 1))))
        .take(24)
        .toList();

    final bool isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    if (isLandscape) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Parte izquierda: Título y Gráfico
          Expanded(
            flex: 3,
            child: Column(
              children: [
                const SizedBox(height: 8),
                Text(
                  locationName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                if (filteredHourly.isNotEmpty)
                  Expanded(child: HourlyWeatherChart(hourlyData: filteredHourly)),
              ],
            ),
          ),
          const VerticalDivider(color: lightBackColor, width: 1),
          // Parte derecha: Lista detallada
          Expanded(
            flex: 2,
            child: _buildHourlyList(filteredHourly),
          ),
        ],
      );
    }

    return Column(
      children: [
        const SizedBox(height: 16),
        Text(
          locationName,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        
        // --- SECCIÓN DEL GRÁFICO ---
        if (filteredHourly.isNotEmpty)
          HourlyWeatherChart(hourlyData: filteredHourly),
        
        const Divider(color: lightBackColor, indent: 20, endIndent: 20),
        
        // --- LISTA DE HORAS ---
        Expanded(child: _buildHourlyList(filteredHourly)),
      ],
    );
  }

  Widget _buildHourlyList(List<HourlyWeather> filteredHourly) {
    if (filteredHourly.isEmpty) {
      return const Center(child: Text("No data available"));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: filteredHourly.length,
      itemBuilder: (context, index) {
        final hour = filteredHourly[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              color: lightBackColor.withValues(alpha: 0.05),
              child: ListTile(
                dense: true,
                leading: Text(
                  DateFormat('HH:00').format(hour.time),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                title: Text("${hour.temperature.toStringAsFixed(1)}°C"),
                subtitle: Row(
                  children: [
                    const Icon(Icons.air, size: 14, color: lightBackColor),
                    const SizedBox(width: 4),
                    Text(
                      "${hour.windSpeed.toInt()} km/h",
                      style: const TextStyle(fontSize: 12, color: lightBackColor),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        WeatherData.getWeatherDescription(hour.weatherCode),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                trailing: Icon(WeatherData.getWeatherIcon(hour.weatherCode), color: secondaryCorporativeColor),
              ),
            ),
          ),
        );
      },
    );
  }
}
