import 'package:flutter/material.dart';
import '../main.dart';
import 'dart:math';

List<double> weight=[1,1,1,0.7];

double frameDistance(List<Offset> a, List<Offset> b){
  double sum=0;
  for(int i=0;i<4;i++){
    sum+=(a[i]-b[i]).distance*weight[i];
  }
  return sum;
}

double multiDTW(List<List<Offset>> A, List<List<Offset>> B){
  int n=A.length;
  int m=B.length;

  List<List<double>> dp=List.generate(
    n,
    (_)=>List.filled(m,double.infinity),
  );

  dp[0][0] = frameDistance(A[0],B[0]);

  for(int i=0;i<n;i++){
    for(int j=0;j<m;j++){
      double cost= frameDistance(A[i],B[j]);

      if(i>0) dp[i][j] = min(dp[i][j], dp[i-1][j]+cost);
      if(j>0) dp[i][j] = min(dp[i][j],dp[i][j-1]+cost);
      if(i>0 && j>0) dp[i][j] = min(dp[i][j], dp[i-1][j-1] +cost);

    }
  }

  return dp[n-1][m-1];
}

Map<String, List<List<List<Offset>>>> templates={
  "ひ": [],
  "に": [],
  "み": [],

};