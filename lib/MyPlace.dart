import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class Myplace extends StatelessWidget {
  const Myplace({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: myBody());
  }

  Widget myBody() {
    //theo chiều dọc
    return Column(children: [block1(), block2(), block3(), block4()]);
  }

  Widget block1() {
    var src =
        "https://d6qyz3em3b312.cloudfront.net/upload/images/media/2019/06/13/shutterstock_1329775601.1920x1080.jpg";
    return Image.network(src, height: 300, width: 600, fit: BoxFit.cover);
  }

  Widget block2() {
    var title = "Oeschinen Lake Campground";
    var subtitle = "Kandersteg, Switzerland";
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row( //chia 2 bên trái phải
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column( //theo chiều dọc
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Text(subtitle, style: TextStyle(color: Colors.grey)),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.star, color: Colors.red),
              Text("41"),
            ],
          ),
        ],
      ),
    );
  }

  Widget block3() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row( //hàng ngang
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column( //xếp icon và chữ theo chiều dọc
            children: [
              Icon(Icons.call, color: Colors.blue),
              Text("CALL", style: TextStyle(color: Colors.blue)),
            ],
          ),
          Column(
            children: [
              Icon(Icons.near_me, color: Colors.blue),
              Text("ROUTE", style: TextStyle(color: Colors.blue)),
            ],
          ),
          Column(
            children: [
              Icon(Icons.share, color: Colors.blue),
              Text("SHARE", style: TextStyle(color: Colors.blue)),
            ],
          ),
        ],
      ),
    );
  }

  Widget block4() {
    var content =
        "Oeschinen Lake is about as blue and beautiful as a lake can be. Nestled in the Jungfrau-Aletsch-Bietschhorn UNESCO World Heritage Site of the Bernese Alps, it is home to magical scenery, azure blue waters, hiking trails, great fishing, and camping. The lake is located at an elevation of 1,004 meters (3,294 feet) above sea level and covers an area of 1.48 square kilometers (0.57 square miles).";
    return Padding(padding: const EdgeInsets.all(20.0), child: Text(content));
  }
}