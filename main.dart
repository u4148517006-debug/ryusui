import 'package:flutter/material.dart';
import 'dart:math';
//import 'inference/classifier.dart';
import 'motion/motion_history.dart';
import 'inference/moving.dart';
import 'inference/indexProb.dart';
import 'inference/movie.dart';
void main() {
  runApp(const MyApp());
}

class FirstApp extends StatelessWidget {
  const FirstApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Text('firstが動いてます'),
      ),
    );
  }
}

class MyApp extends StatefulWidget{
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class LinePainter extends CustomPainter{
  final List<Offset> fingers;
  final Offset? center;
  LinePainter(this.fingers, this.center);
  @override
  void paint(Canvas canvas, Size size){
    if (center == null) return;
    final paint = Paint()
    ..color = Colors.grey
    ..strokeWidth=3;

    for(int i=0;i<fingers.length;i++){
      Offset f=fingers[i];
      Offset p=center! + centerAdjust[i];
      canvas.drawLine(f, p, paint);
    }

  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate)=> true;
}

class LinePainters extends CustomPainter{
  final List<Offset> fingers;
  final List<Offset> centers;
  LinePainters(this.fingers, this.centers);
  @override
  void paint(Canvas canvas, Size size){
    final paint = Paint()
    ..color = Colors.grey
    ..strokeWidth=3;

    for(int i=0;i<fingers.length;i++){
      Offset f=fingers[i];
      Offset p=centers[i];
      canvas.drawLine(f, p, paint);
    }

  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate)=> true;
}

class FingerLines extends CustomPainter{
  final  List<Offset> middles;
  FingerLines(this.middles);
  @override paint(Canvas canvas, Size size){
    final paint = Paint()
    ..color = Colors.grey
    ..strokeWidth=5;

    for(int i=0;i<middles.length-1;i++){
      Offset f=middles[i];
      Offset p=middles[i+1];
      canvas.drawLine(f,p,paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate)=> true;
}

const keysNames = [
  ["J", "U", "M", "H", "Y", "N", "Offset"],   // index
  ["K", "I", ",", "Offset"],                 // middle
  ["L", "O", ".", "Offset"],                 // ring
  [";", "P", "?", "Offset"],                      // small
];
Map<String,List<List<List<Offset>>>> templates={};
const double keySize=41;
const double waterSize=20;
const Offset stay=Offset(0, 0);
final Offset moveUp=Offset(keySize*-0.23,keySize*2.2);
final Offset moveDown=Offset(keySize*0.23,keySize*-2.2);
final Offset moveLeft=Offset(keySize*-2.14,0);
final List<Offset> threeKeys=[stay,moveUp,moveDown,moveUp*2];
final List<List<Offset>> keysPositions = [
  [stay,moveUp,moveDown,moveLeft,moveLeft+moveUp,moveLeft+moveDown,moveUp*2],
  threeKeys,
  threeKeys,
  threeKeys,
];
final List<Offset> centerAdjust=[
  Offset(keySize*-3.7,keySize*-0.2),
  Offset(keySize*-1.3,keySize*-1.3),
  Offset(keySize*1.3,keySize*-1.3),
  Offset(keySize*3.5,keySize*-0.2),
];

Offset lerp(Offset a, Offset b, double t){
  return a*(1-t)+b*t;
}

Offset archer(Offset a, Offset b){
  double dis= sqrt((a.dx-b.dx)*(a.dx-b.dx)+(a.dy-b.dy)*(a.dy-b.dy));
  Offset answer;
  double ratio=dis/(4.3*keySize);
  double speed=ratio*ratio*ratio*ratio/58;
  if(speed>5){
    speed=5;
  }
  answer=lerp(a,b,speed);

  return answer;
}

bool isTapLike(int finger){
  final lastMotion=motionHistory[motionHistory.length-1];
  final v=lastMotion.speed[finger];
  final a=lastMotion.acceleration[finger];
  return (v.distance<50)&&(v.dx*a.dx+v.dy*a.dy<0);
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

String positiontoString(String title, Offset offset, int positionLength){
  String newtextDx=offset.dx.toString().substring(0,positionLength);
  String newtextDy=offset.dy.toString().substring(0,positionLength);       
  return "$title X: $newtextDx Y: $newtextDy";        
}

class _MyAppState extends State<MyApp> {
  Map<int, Offset> touches={};
  List<Offset> realFingers=[];
  List<Offset> stableFingers=[];
  Offset? realCenter;
  Offset? stableCenter;
  Map<int, List<Offset>> trails={};
  List<Offset> adjustedCenters=[];
  List<double> fourAngles=[];
  List<Offset> middleFingers=[];
  List<bool> lineMovings=[false,false,false,false];
  String currentText = "";
  int index=0;
  bool isRecording=false;
  List<List<Offset>> currentSequence=[];
  String recordingLabel="U";
  


  @override
  Widget build(BuildContext context) {

    List<Offset> points = touches.values.toList();
    List<Offset> currentRotated =[];

    Offset circleCenterFrom2Points(Offset a, Offset b) { //人差し指と小指から手首を求める
      final v = b - a;
      Offset rotate(Offset v, double rad, double c) {
        return Offset(
          ( v.dx * cos(rad) - v.dy * sin(rad) ) * c,
          ( v.dx * sin(rad) + v.dy * cos(rad) ) * c,
        );
      }
      final e1 = a + rotate(v,  pi * 0.3, 1.35);
      final e2 = a + rotate(v,  -pi * 0.3, 1.35);
      return (e1.dy > a.dy) ? e1 : e2;
    }
    Offset mean(List<Offset> pts){
      return pts.reduce((a,b) => a+b ) / pts.length.toDouble();
    }
    List<Offset> sortByPrincipalAxis(List<Offset> points){

      final c=mean(points);

      double sxx=0,syy=0,sxy=0;
      for(final p in points){
        final dx=p.dx-c.dx;
        final dy=p.dy-c.dy;
        sxx+=dx*dx;
        syy+=dy*dy;
        sxy+=dx*dy;
      }

      final theta=0.5*atan2(2*sxy,sxx-syy);
      final axis = Offset(cos(theta),sin(theta));

      points.sort((a,b){
        final da=(a-c).dx*axis.dx+(a-c).dy*axis.dy;
        final db=(b-c).dx*axis.dx+(b-c).dy*axis.dy;
        return da.compareTo(db);
      });
      return points;
    }
    if (points.length >= 4) {
      //center=circleCenterFrom3Points(points[0],points[3]);
      points=sortByPrincipalAxis(points);
      realFingers=points.take(4).toList();
      realCenter=circleCenterFrom2Points(points[0],points[3]);
      
      if(stableFingers.isEmpty || stableCenter==null || adjustedCenters.isEmpty || fourAngles.isEmpty ){
        stableFingers = List.from(realFingers);
        stableCenter = realCenter;
        adjustedCenters = [stableCenter!,stableCenter!,stableCenter!,stableCenter!];
        Offset u = adjustedCenters[1]-stableFingers[1];
        double p = atan2(u.dy,u.dx)+pi/2;
        fourAngles=[p,p,p,p];
      }
      for(int i=0;i<4;i++){
        //stableFingers[i]=lerp(stableFingers[i], realFingers[i],0.005);
        stableFingers[i]=archer(stableFingers[i], realFingers[i]);
      }
      stableCenter = (stableCenter==null)
        //?realCenter: lerp(stableCenter!, realCenter!, 0.01);
        ?realCenter: archer(stableCenter!, realCenter!);
      Offset centerLine = stableFingers[1] - stableCenter!;
      double centerAngle=atan2(centerLine.dy,centerLine.dx)+pi/2;
      for(int i=0;i<stableFingers.length;i++){
        Offset u = centerAdjust[i];
        final centerRotated=Offset(
          u.dx*cos(centerAngle) - u.dy*sin(centerAngle),
          u.dx*sin(centerAngle) + u.dy*cos(centerAngle),
        );
        Offset p=stableCenter! + centerRotated;
        adjustedCenters[i]=p;
      }

      for(int i=0;i<stableFingers.length;i++){
        Offset u = stableFingers[i] - adjustedCenters[i];
        final  p = atan2(u.dy,u.dx) + pi/2;
        fourAngles[i]=p;
      }
    }

    return MaterialApp(
      home: Scaffold(
        body: Listener(
          onPointerDown: (event) {
            setState(() {
              touches[event.pointer] = event.localPosition;
            });
          },
          onPointerMove: (event) {
            setState(() {
              touches[event.pointer] = event.localPosition;

              trails.putIfAbsent(event.pointer, ()=>[]);
              trails[event.pointer]!.add(event.localPosition);

              if(trails[event.pointer]!.length>30){
                trails[event.pointer]!.removeAt(0);
              }
            });
          },
          onPointerUp: (event) {
            setState(() {
              touches.remove(event.pointer);
              trails.remove(event.pointer);
            });
          },
          
          child: Stack(
            children: [
              Container(color: Colors.white),
              CustomPaint(
                size: Size.infinite,
                painter: LinePainters(stableFingers, adjustedCenters),
              ),
              
              ...stableFingers.asMap().entries.map((entry) {
                int i = entry.key;
                Offset pos = entry.value;
                final angle=fourAngles[i];
                Offset newPosition=realFingers[i]-stableFingers[i];
                double rotatedpositionDx = newPosition.dx*cos(angle) + newPosition.dy*sin(angle);
                double rotatedpositionDy = newPosition.dx*sin(angle) -  newPosition.dy*cos(angle);
                Offset rotatedPosition= Offset(rotatedpositionDx,rotatedpositionDy);
                currentRotated.add(rotatedPosition);
                if (i==3){
                  updateMotionHistory(currentRotated);
                  lineMovings=isMoving();
                  if(isRecording){
                    currentSequence.add(List.from(currentRotated));
                  }
                }

                if (i==3){
                  onFrameUpdate(currentText);
                }
                
                List<Offset> fingerdKeys=[];
                for(int p=0;p<keysNames[i].length;p++){
                  final offset = keysPositions[i][p];
                  final rotated = Offset(
                    offset.dx*cos(angle) + offset.dy*sin(angle),
                    offset.dx*sin(angle) - offset.dy*cos(angle),
                  );
                  final keyPos=pos+rotated;
                  fingerdKeys.add(keyPos);
                }
                
                return Stack(
                  children: List.generate(keysNames[i].length,(m){
                    String label="";
                    double fSize=keySize/2;
                    if(m<keysNames[i].length-1){
                      label = keysNames[i][m];
                      fSize = keySize/2;
                    }else{
                      if(motionHistory.length>5){
                        if(lineMovings[i]){
                          label="動いてる";
                        }else{
                          label="待機状態";
                        }
                        /*String estimatedKey="";
                        if(isTapLike(i)){
                          String key=keysNames[i][argmax(greens)];
                          estimatedKey = "$label \n $key";
                        }
                        final lastMotion = motionHistory[motionHistory.length-1];
                        String tposition = positiontoString("",lastMotion.rotatedPositions[i],3);
                        String tspeed = positiontoString("",lastMotion.speed[i],3);
                        String tacceleration = positiontoString("",lastMotion.acceleration[i],3);
                        //label = "$tposition \n $tspeed  \n $tacceleration + \n $currentKey \n $estimatedKey";
                        label = "$tposition \n $tspeed  \n $tacceleration";
                        fSize = keySize/4;*/
                        fSize= keySize/4;
                      }
                    }
                    
                    return Positioned(
                      left: fingerdKeys[m].dx - keySize,
                      top: fingerdKeys[m].dy - keySize,
                      child:
                        Transform.rotate(
                          angle: angle,
                          child: Container(
                            width: 2*keySize,
                            height: 2*keySize,
                            decoration: BoxDecoration(
                              color:(motionHistory.isNotEmpty) 
                                ? probColor(motionHistory.last.keyProbs[i][m])
                                : Colors.white,
                              //color: Colors.white,
                              border: Border.all(color: Colors.black,width:3),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child:Stack(
                              alignment: Alignment.center,
                              children: [
                                Text(label, style: TextStyle(fontSize : fSize)),
                              ],
                            ),
                          ),
                        ),
                    );
                  }),
                );
              }),

              FloatingActionButton(
                
                onPressed:(){
                  setState((){
                    if(!isRecording){
                      currentSequence.clear();
                      isRecording = true;
                    }else{
                      isRecording = false;
                      addTemplate(recordingLabel, currentSequence);
                    }
                  });
                },
                child: Icon(isRecording ? Icons.stop : Icons.fiber_manual_record),
              ),

              if (stableCenter != null)

                Positioned(
                  left: stableCenter!.dx - 150,
                  top: stableCenter!.dy - 150,
                  child: Column(
                    children: [
                      Container(
                        width: 300,
                        height: 300,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.black,
                            width:5,
                          ),
                          color: Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
                
                ...trails.entries.map((entry){
                  final points=entry.value;
                  index=0;
                  return Stack(
                    children:points.asMap().entries.map((e){
                      int i=e.key;
                      Offset p = e.value;

                      double t=i / points. length;
                      Color ryusui=Colors.blue;
                      if(lineMovings[index]) ryusui=Colors.red;

                      return Positioned(
                        left: p.dx - waterSize,
                        top: p.dy - waterSize,
                        child: Container(
                          width: waterSize + waterSize*t,
                          height:waterSize + waterSize*t,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color.lerp(ryusui,const Color.fromARGB(0, 255, 255, 255),1-t),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }),
              // main.dart の Stack 内に追加
              /*Positioned(
                top: 20,
                left: 20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: CustomPaint(
                    painter: PreviewPainter(currentSequence), // normalizeしたデータを描画する専用クラスを別途作成
                  ),
                (,
              ),*/
            ]
          ),
        ),
      ),

    );

  }
}
