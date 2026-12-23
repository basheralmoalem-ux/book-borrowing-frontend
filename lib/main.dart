import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget{
  @override
  Widget build(BuildContext context){
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text("title")),
        body:Card(
        color:Colors.red,
        child: ListTile( 
          leading: Text("1"),
          onTap: (){
            print("on tap");
          },
          title: Text("basheer"),
          subtitle: Text("age 20"),
          trailing: Text("2006"),
        )
          )
        )  
      );
  }
}