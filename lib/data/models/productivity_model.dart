class ProductivityData {
  final double productivity;
  final double totalVolume;
  final double area;
  final double marketValue;
  final String harvestDate;
  final List<ChartPoint> chartPoints;
  final List<Factor> factors;
  final List<Phase> phases;

  ProductivityData({
    required this.productivity,
    required this.totalVolume,
    required this.area,
    required this.marketValue,
    required this.harvestDate,
    required this.chartPoints,
    required this.factors,
    required this.phases,
  });

  factory ProductivityData.fromAnalysis(double currentNdvi) {
    // Simulate productivity based on NDVI
    final productivity = 5000 * currentNdvi;
    return ProductivityData(
      productivity: productivity,
      totalVolume: (productivity * 50) / 1000,
      area: 50.0,
      marketValue: (productivity * 50) * 1.5,
      harvestDate: '15/10/2026',
      chartPoints: List.generate(15, (i) {
        final progress = i / 14;
        return ChartPoint(
          week: 'S${i + 1}',
          real: productivity * progress * (0.9 + (i % 3) * 0.05),
          ideal: 5000 * progress,
        );
      }),
      factors: [
        Factor(name: 'NDVI', value: currentNdvi > 0.6 ? 'Excelente' : 'Atenção', type: currentNdvi > 0.6 ? 'positive' : 'warning'),
        Factor(name: 'Solo', value: 'Umidade OK', type: 'positive'),
      ],
      phases: [
        Phase(name: 'Plantio', status: 'completed'),
        Phase(name: 'V4', status: 'completed'),
        Phase(name: 'Floração', status: 'current'),
        Phase(name: 'Colheita', status: 'upcoming'),
      ],
    );
  }

  factory ProductivityData.empty() {
    return ProductivityData(
      productivity: 0,
      totalVolume: 0,
      area: 0,
      marketValue: 0,
      harvestDate: '--',
      chartPoints: [],
      factors: [],
      phases: [],
    );
  }
}

class ChartPoint {
  final String week;
  final double real;
  final double ideal;

  ChartPoint({required this.week, required this.real, required this.ideal});
}

class Factor {
  final String name;
  final String value;
  final String type;

  Factor({required this.name, required this.value, required this.type});
}

class Phase {
  final String name;
  final String status;

  Phase({required this.name, required this.status});
}
