import 'package:flutter/material.dart';
import '../motion/motion_history.dart';

List<double> indexProb(Offset x, List<Offset> yList){
  List<double> values=[];
  double sum=0;
  double g(Offset x,Offset mu){
    Offset u=x-mu;
    return 1 / ( 1 + (u.dx*u.dx + u.dy*u.dy) );
  }
  for(int k=0 ;k < yList.length; k++){
    double h=g(x,yList[k]);
    values.add(h);
    sum=sum+h;
  }

  List<double> greens=[];
  for(int k=0;k<yList.length;k++){
    greens.add( values[k] / sum );
  } 
  return greens;
} 