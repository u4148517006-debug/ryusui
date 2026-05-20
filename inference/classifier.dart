import '../motion/motion_history.dart';
import 'package:flutter/material.dart';
import 'dart:math';

/*Map<String, List<Offset>> templates={
  "K": [...],
  "I": [...],
}

List<Offset> resample(List<Offset> input, int targetLength){
  List<Offset> result = [];
  for ( int i=0; i< targetLength; i++){
    double t = i / (targetLength - 1);
    int idx = (t*(input.length-1)).floor();
    result.add(input[idx]);
  }
  return result;
}

double dtw(List<Offset> a, List<Offset> b){
  int n = a.length;
  int m = b.length;

  List<List<double>> dp=
    List.generate(n, (_) => List.filled(m,double.infinity));

  dp[0][0] = (a[0] - b[0]).distance;

  for (int i=0; i<n; i++){
    for(int j=0; j<m; j++){
      double cost = (a[i] - b[j]).distance;

      if(i>0) dp[i][j] = min(dp[i][j], dp[i-1][j] + cost);
      if(j>0) dp[i][j] = min(dp[i][j], dp[i][j-1] + cost);
      if(i>0 && j>0){
        dp[i][j] = min(dp[i][j], dp[i-1][j-1]+cost);
      }
    }
  }
}

String infer(List<MotionFrame> history){
  if ( history.length<5) return "";
  final sampled = resample(input, 20);

  double bestScore = double.infinity;
  String bestKey = "";



  Map<String, List<Offset>> templates ={
    "K": [...],
    "I": [...],
  };

  templates.forEach((key, template){
    double score = dtw(sampled, template);
    if(score< bestScore){
      bestScore = score;
      bestKey = key;
    }
  });
  //
  return bestKey;
}*/

String infer(List<MotionFrame> history){
  return "";
}