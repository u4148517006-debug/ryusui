import '../inference/classifier.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../inference/indexProb.dart';



class MotionFrame{
  final DateTime time;
  final List<Offset> rotatedPositions;
  final List<Offset> speed;
  final List<Offset> acceleration;
  final List<List<double>> keyProbs;
  final List<int> currentKey;
  
  MotionFrame({
    required this.time,
    required this.rotatedPositions,
    required this.speed,
    required this.acceleration,
    required this.keyProbs,
    required this.currentKey,
  });
}

List<double> greens=[];

Offset velocity(int finger){
  if(motionHistory.length<2) return Offset.zero;

  final a = motionHistory[motionHistory.length-2];
  final b = motionHistory.last;

  final dt=b.time.difference(a.time).inMilliseconds/1000.0;
  if(dt==0) return Offset.zero;

  return (b.rotatedPositions[finger]-a.rotatedPositions[finger])/dt;
}

Offset acceleration(int finger){
  if (motionHistory.length<3) return Offset.zero;
  final v1=velocityFromFrames(motionHistory.length-3,motionHistory.length-2,finger);
  final v2=velocityFromFrames(motionHistory.length-2,motionHistory.length-1,finger);
  return v2-v1;
}
  
Offset velocityFromFrames(int i,int j, int finger){  
  final a= motionHistory[i];
  final b= motionHistory[j];
  final dt=b.time.difference(a.time).inMilliseconds / 1000.0;
  if( dt== 0 ) return Offset.zero;

  return (b.rotatedPositions[finger]-a.rotatedPositions[finger])/dt;
}

List<MotionFrame> motionHistory=[];
const Duration historyDuration = Duration(seconds:3);

void updateMotionHistory(List<Offset> rotatedPositions){
  final now= DateTime.now();
  List<Offset> speedf=[];
  List<Offset> accelf=[];
  List<List<double>> probs=[];
  List<int> argmaxs=[];
  for(int i=0;i<4;i++){
    speedf.add(velocity(i));
    Offset red=acceleration(i);
    if(red.distance<64) red = Offset(0,0);
    accelf.add(red);
  }
  for(int i=0;i<4;i++){
    List<double> green=indexProb(rotatedPositions[i],keysPositions[i]);
    probs.add(green);
    argmaxs.add(argmax(probs[i]));
  }
  motionHistory.add(
    MotionFrame(
      time: now,
      rotatedPositions: List.from(rotatedPositions),
      speed: speedf,
      acceleration: accelf,
      keyProbs: probs,
      currentKey: argmaxs,
    ),
  );

  motionHistory.removeWhere(
    (f)=>now.difference(f.time)>historyDuration,
  );
}

int argmax(List<double> xs){ 
  int idx=0;
  double best=xs[0];
  for(int i=1;i<xs.length;i++){
    if(xs[i]>best){
      best=xs[i];
      idx=i;
    }
  }
  return idx;
}

String onFrameUpdate(String nowText){
  String currentText=nowText;
  if(motionHistory.length>5){
    final result = infer(motionHistory);
    if(result!= ""){
      currentText += result;
    }
  }
  return currentText;
}

Color probColor(double p){
  return Color.lerp(
    Colors.white,
    Colors.green,
    p,
  )!;
}