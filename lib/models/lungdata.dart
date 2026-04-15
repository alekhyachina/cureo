import 'dart:convert';

class LungData{
  final String id;
  final double? gender;
  final double? age;
  final double? smoking;
  final double? yellow_fingers;
  final double? anxiety;
  final double? peer_pressure;
  final double? chronic_disease;
  final double? fatigue;
  final double? allergy;
  final double? wheezing;
  final double? alcohol;
  final double? coughing;
  final double? shortness_of_breath;
  final double? swallowing_difficulty;
  final double? chest_pain;
  final String predictionResult;
  final String predictedProbability;

  LungData({
    required this.id,
    required this.gender,
    required this.age,
    required this.smoking,
    required this.yellow_fingers,
    required this.anxiety,
    required this.peer_pressure,
    required this.chronic_disease,
    required this.fatigue,
    required this.allergy,
    required this.wheezing,
    required this.alcohol,
    required this.coughing,
    required this.shortness_of_breath,
    required this.swallowing_difficulty,
    required this.chest_pain,
    required this.predictionResult,
    required this.predictedProbability,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'gender': gender,
      'age': age,
      'smoking': smoking,
      'yellow_fingers': yellow_fingers,
      'anxiety': anxiety,
      'peer_pressure': peer_pressure,
      'chronic_disease': chronic_disease,
      'fatigue': fatigue,
      'allergy': allergy,
      'wheezing': wheezing,
      'alcohol': alcohol,
      'coughing': coughing,
      'shortness_of_breath': shortness_of_breath,
      'swallowing_difficulty': swallowing_difficulty,
      'chest_pain': chest_pain,
      'predictionResult': predictionResult,
      'predictedProbability': predictedProbability,
    };
  }

  factory LungData.fromMap(Map<String, dynamic> map) {
    return LungData(
      id: map['id'] ?? '',
      gender: map['gender'] ?? 0.0,
      age: map['age'] ?? 0.0,
      smoking: map['smoking'] ?? 0.0,
      yellow_fingers: map['yellow_fingers'] ?? 0.0,
      anxiety: map['anxiety'] ?? 0.0,
      peer_pressure: map['peer_pressure'] ?? 0.0,
      chronic_disease: map['chronic_disease'] ?? 0.0,
      fatigue: map['fatigue'] ?? 0.0,
      allergy: map['allergy'] ?? 0.0,
      wheezing: map['wheezing'] ?? 0.0,
      alcohol: map['alcohol'] ?? 0.0,
      coughing: map['coughing'] ?? 0.0,
      shortness_of_breath: map['shortness_of_breath'] ?? 0.0,
      swallowing_difficulty: map['swallowing_difficulty'] ?? 0.0,
      chest_pain: map['chest_pain'] ?? 0.0,
      predictionResult: map['predictionResult'] ?? '',
      predictedProbability: map['predictedProbability'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory LungData.fromJson(String source) => LungData.fromMap(json.decode(source));
}