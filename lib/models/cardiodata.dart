import 'dart:convert';

class CardioData{
  final String id;
  final double? age;
  final double? height;
  final double? weight;
  final double? gender;
  final double? ap_hi;
  final double? ap_lo;
  final double? cholesterol;
  final double? gluc;
  final double? smoke;
  final double? alco;
  final double? activ;
  final String predictionResult;
  final String predictedProbability;

  CardioData({
    required this.id, 
    required this.age, 
    required this.height,
    required this.weight,
    required this.gender, 
    required this.ap_hi, 
    required this.ap_lo,
    required this.cholesterol,
    required this.gluc,
    required this.smoke,
    required this.alco,
    required this.activ,
    required this.predictedProbability,
    required this.predictionResult
  });
  
  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'age': age,
      'height': height,
      'weight': weight,
      'gender': gender,
      'ap_hi': ap_hi,
      'ap_lo': ap_lo,
      'cholesterol': cholesterol,
      'gluc': gluc,
      'smoke': smoke,
      'alco': alco,
      'activ': activ,
      'predictedProbability': '',
      'predictionResult': '',
    };
  }

  factory CardioData.fromMap(Map<String, dynamic> map) {
    return CardioData(
      id: map['_id'] ?? '',
      age: map['age'] ?? 0,
      height: map['height'] ?? 0,
      weight: map['weight'] ?? 0,
      gender: map['gender'] ?? 0,
      ap_hi: map['ap_hi'] ?? 0,
      ap_lo: map['ap_lo'] ?? 0,
      cholesterol: map['cholesterol'] ?? 0,
      gluc: map['gluc'] ?? 0,
      smoke: map['smoke'] ?? 0,
      alco: map['alco'] ?? 0,
      activ: map['activ'] ?? 0,
      predictedProbability: map['predictedProbability'] ?? '',
      predictionResult: map['predictionResult'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory CardioData.fromJson(String source) => CardioData.fromMap(json.decode(source));
}