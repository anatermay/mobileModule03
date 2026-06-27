// =============================================================================
//  VISTA SEMANAL: El pronóstico de los próximos 7 días
//  Muestra una lista con las temperaturas máximas y mínimas de la semana.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'weather_data.dart';
import 'weather_chart.dart';
import 'package:medium_weather_app/theme/app_theme.dart';

class WeeklyView extends StatelessWidget {
  final String locationName;
  final List<DailyWeather> dailyData;

  const WeeklyView({
    super.key,
    required this.locationName,
    required this.dailyData,
  });

  @override
  Widget build(BuildContext context) {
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
                if (dailyData.isNotEmpty)
                  Expanded(child: WeeklyWeatherChart(dailyData: dailyData)),
              ],
            ),
          ),
          const VerticalDivider(color: lightBackColor, width: 1),
          // Parte derecha: Lista detallada
          Expanded(
            flex: 2,
            child: _buildDailyList(dailyData),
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
        
        // --- SECCIÓN DEL GRÁFICO SEMANAL ---
        if (dailyData.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _LegendItem(color: primaryCorporativeColor, label: "Max"),
                SizedBox(width: 12),
                _LegendItem(color: secondaryCorporativeColor, label: "Min"),
              ],
            ),
          ),
          WeeklyWeatherChart(dailyData: dailyData),
        ],

        const Divider(color: lightBackColor, indent: 20, endIndent: 20),
        
        if (dailyData.isEmpty)
          const Expanded(child: Center(child: Text("No data available")))
        else
          Expanded(child: _buildDailyList(dailyData)),
      ],
    );
  }

  Widget _buildDailyList(List<DailyWeather> dailyData) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: dailyData.length,
      itemBuilder: (context, index) {
        final day = dailyData[index];
        final isToday = index == 0;

        return Card(
          color: lightBackColor.withValues(alpha: 0.05),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Fecha y Día.
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isToday ? "Today" : DateFormat('EEEE').format(day.date),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isToday ? secondaryCorporativeColor : lightBackColor,
                        ),
                      ),
                      Text(
                        DateFormat('MMM d').format(day.date),
                        style: const TextStyle(fontSize: 12, color: lightBackColor),
                      ),
                    ],
                  ),
                ),
                // Icono y Clima.
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      Icon(WeatherData.getWeatherIcon(day.weatherCode), color: secondaryCorporativeColor),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          WeatherData.getWeatherDescription(day.weatherCode),
                          style: const TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                // Máxima y Mínima.
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "${day.maxTemp.toInt()}°C",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: primaryCorporativeColor),
                      ),
                      Text(
                        "${day.minTemp.toInt()}°C",
                        style: const TextStyle(color: secondaryCorporativeColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: lightBackColor)),
      ],
    );
  }
}
