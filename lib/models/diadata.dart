import 'dart:convert';

class DiaData{
  final String id;
  final double? age;
  final double? gender;
  final double? polyuria;
  final double? polydipsia;
  final double? sudden_weight_loss;
  final double? weakness;
  final double? polyphagia;
  final double? genital_thrush;
  final double? visual_blurring;
  final double? itching;
  final double? irritability;
  final double? delayed_healing;
  final double? partial_paresis;
  final double? muscle_stiffness;
  final double? alopecia;
  final double? obesity;
  final String predictionResult;
  final String predictedProbability;

  DiaData({
    required this.id, 
    required this.age, 
    required this.gender,
    required this.polyuria,
    required this.polydipsia, 
    required this.sudden_weight_loss, 
    required this.weakness,
    required this.polyphagia,
    required this.genital_thrush,
    required this.visual_blurring,
    required this.itching,
    required this.irritability,
    required this.delayed_healing,
    required this.partial_paresis,
    required this.muscle_stiffness,
    required this.alopecia,
    required this.obesity,
    required this.predictedProbability,
    required this.predictionResult
  });
  
  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'age': age,
      'gender': gender,
      'polyuria': polyuria,
      'polydipsia': polydipsia,
      'sudden_weight_loss': sudden_weight_loss,
      'weakness': weakness,
      'polyphagia': polyphagia,
      'genital_thrush': genital_thrush,
      'visual_blurring': visual_blurring,
      'itching': itching,
      'irritability': irritability,
      'delayed_healing': delayed_healing,
      'partial_paresis': partial_paresis,
      'muscle_stiffness': muscle_stiffness,
      'alopecia': alopecia,
      'obesity': obesity,
      'predictedProbability': '',
      'predictionResult': '',
    };
  }

  factory DiaData.fromMap(Map<String, dynamic> map) {
    return DiaData(
      id: map['_id'] ?? '',
      age: map['age'] ?? 0,
      gender: map['gender'] ?? 0,
      polyuria: map['polyuria'] ?? 0,
      polydipsia: map['polydipsia'] ?? 0,
      sudden_weight_loss: map['sudden_weight_loss'] ?? 0,
      weakness: map['weakness'] ?? 0,
      polyphagia: map['polyphagia'] ?? 0,
      genital_thrush: map['genital_thrush'] ?? 0,
      visual_blurring: map['visual_blurring'] ?? 0,
      itching: map['itching'] ?? 0,
      irritability: map['irritability'] ?? 0,
      delayed_healing: map['delayed_healing'] ?? 0,
      partial_paresis: map['partial_paresis'] ?? 0,
      muscle_stiffness: map['muscle_stiffness'] ?? 0,
      alopecia: map['alopecia'] ?? 0,
      obesity: map['obesity'] ?? 0,
      predictedProbability: map['predictedProbability'] ?? '',
      predictionResult: map['predictionResult'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory DiaData.fromJson(String source) => DiaData.fromMap(json.decode(source));
}