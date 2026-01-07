import 'package:flutter/material.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    //Cây Scaffold, 5 cành.
    return Scaffold(
      body: myBoDy(),
    ); 
  }
  //Hàm myBoDy trả về giá trị kiểu Widget
  Widget myBoDy(){
    //cành center này chỉ có 1 và chỉ 1 con là Text
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(child: Text("Xin chào mọi người", style: TextStyle(color: Colors.red, fontSize: 30),
          )
        ),
        Icon(Icons.heart_broken, size: 100,color: Colors.red),
        Text("Lớp lập trình di động", style: TextStyle(color: Colors.blue, fontSize: 30))
      ],//Column
    );//center //nằm ngoài dấu ngoặc nhọn, thuộc tính bắt buộc
  }
}