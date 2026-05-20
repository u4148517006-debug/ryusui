import 'package:flutter/material.dart';
import '../motion/motion_history.dart';

int pointsLength=4;
List<MotionFrame> recent=motionHistory;

void recentSet(){
  recent.skip(motionHistory.length-pointsLength).toList();
}


List<bool> isMoving(){
  List<bool> answer=[];
  if(motionHistory.length<pointsLength) return [false,false,false,false];
  recentSet;
  for(int finger=0;finger<4;finger++){
    final recent = motionHistory
      .skip(motionHistory.length-pointsLength)
      .toList();

    final pts = recent.map((f)=> f.rotatedPositions[finger]).toList();
    final vels = recent.map((f)=>f.speed[finger]).toList();

    //final v = vels.last.distance;
    final v = lineSpeed(finger);
    final s = straightness(pts);
    final d = directionVariance(vels);

    answer.add( v>20 && s<3 );
  }
  return answer;
}

double lineSpeed(int finger){
  Offset lineLength=recent.last.rotatedPositions[finger] - recent.first.rotatedPositions[finger];
  double a = lineLength.distance ;
  return a / pointsLength;
}

double straightness(List<Offset> pts){
  if (pts.length<2) return 0;

  final start = pts.first;
  final end = pts.last;
  final base = end - start;
  final baseLen = base.distance;
  if(baseLen==0 ) return 0;

  double sum=0;
  for(final p in pts){
    final ap = p - start;
    final proj = (ap.dx*base.dx+ ap.dy*base.dy) / baseLen;
    final closet = start + base * (proj/baseLen);
    sum+=(p-closet).distance;
  }
  return sum/pts.length;
}

double directionVariance(List<Offset> vList){
  if(vList.length<2) return 999;

  double sum=0;
  for(int i=1;i<vList.length;i++){
    final a = vList[i-1];
    final b = vList[i];
    final dot = a.dx*b.dx + a.dy*b.dy;
    sum += dot;
  }
  return sum / vList.length;
}