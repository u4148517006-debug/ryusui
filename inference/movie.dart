import 'package:flutter/material.dart';
import 'dart:convert';

typedef Sequence=List<Frame>;
typedef Frame=List<Offset>;

void addTemplate(String key, List<List<Offset>> raw) {
  if (raw.isEmpty) return;
  final norm = normalize(raw);
  
  // jsonEncode が扱える List<List<Map<String, double>>> に変換
  final List<List<Map<String, double>>> exportable = norm.map((frame) =>
    frame.map((p) => {
      'dx': p.dx, 
      'dy': p.dy
    }).toList()
  ).toList();

  String jsonExport = jsonEncode(exportable);
  
  print("--- DATA START($key) ---");
  print(jsonExport);
  print("--- DATA END ---");
}

Sequence normalize(Sequence seq){
  if(seq.isEmpty) return seq;

  final base = seq.first[0];

  // 平行移動
  List<Frame> shifted = seq.map((frame){
    return frame.map((p)=> p - base).toList();
  }).toList();

  // スケール
  double maxDist = 0;
  for(final frame in shifted){
    for(final p in frame){
      if(p.distance > maxDist) maxDist = p.distance;
    }
  }
  if(maxDist == 0) maxDist = 1;

  List<Frame> scaled = shifted.map((frame){
    return frame.map((p)=> p / maxDist).toList();
  }).toList();

  return scaled;
}